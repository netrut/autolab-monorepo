import { Response } from 'express';
import { Prisma } from '@prisma/client';
import { AuthRequest } from '../middleware/auth.middleware.js';
import { createNotification } from '../services/notificationService.js';
import prisma from '../config/prisma.js';


const INVOICE_INCLUDE = {
  service: {
    include: {
      items: { orderBy: { created_at: 'asc' as const } },
      vehicle: {
        select: {
          brand: true, model: true, year: true,
          registration_number: true, vehicle_type: true, fuel_type: true,
        },
      },
    },
  },
};

export const invoiceController = {

  // POST /api/invoices — create invoice for a service record
  async create(req: AuthRequest, res: Response) {
    try {
      const { service_id, footer_text, notes, discount_type, discount_value, payment_status } = req.body as {
        service_id: string;
        footer_text?: string;
        notes?: string;
        discount_type?: string;
        discount_value?: number;
        payment_status?: string;
      };

      if (!service_id) {
        return res.status(400).json({ error: 'service_id is required' });
      }

      // Check if invoice already exists for this service
      const existing = await prisma.invoice.findUnique({
        where: { service_id },
        include: INVOICE_INCLUDE,
      });
      if (existing) {
        // Update discount/payment if re-generating
        const itemsCostEx = Number(existing.items_cost ?? 0);
        const labourCostEx = Number(existing.labour_cost ?? 0);
        const discType = discount_type ?? existing.discount_type ?? 'amount';
        const discVal = discount_value ?? Number(existing.discount_value ?? 0);
        const discAmt = discType === 'percent'
          ? Math.round(((itemsCostEx + labourCostEx) * discVal) / 100 * 100) / 100
          : discVal;
        const updated = await prisma.invoice.update({
          where: { service_id },
          data: {
            discount_type: discType,
            discount_value: new Prisma.Decimal(discVal),
            discount_amount: new Prisma.Decimal(discAmt),
            total_cost: new Prisma.Decimal(Math.max(0, itemsCostEx + labourCostEx - discAmt)),
            payment_status: payment_status ?? existing.payment_status,
            footer_text: footer_text ?? existing.footer_text,
          },
          include: INVOICE_INCLUDE,
        });
        return res.json(updated);
      }

      // Fetch service record
      const service = await prisma.vehicleService.findUnique({
        where: { id: service_id },
        include: { items: true },
      });
      if (!service) {
        return res.status(404).json({ error: 'Service record not found' });
      }

      // Generate invoice number: <PREFIX>-<year>-<seq> (per centre)
      const year = new Date().getFullYear();
      const centreId = service.service_center_id;
      let prefix = 'INV';
      if (centreId) {
        const centre = await prisma.serviceCenter.findUnique({ where: { id: centreId }, select: { name: true } });
        if (centre) prefix = centre.name.split(' ').map((w: string) => w[0]).join('').toUpperCase().slice(0, 3);
      }
      const count = await prisma.invoice.count({ where: centreId ? { service_center_id: centreId } : {} });
      const invoiceNumber = `${prefix}-${year}-${String(count + 1).padStart(4, '0')}`;

      const itemsCost = service.items.reduce(
        (sum, i) => sum + Number(i.cost ?? 0), 0
      );
      const labourCost = Number(service.labour_cost ?? 0);
      const subtotal = itemsCost + labourCost;

      const discType = discount_type ?? 'amount';
      const discVal = discount_value ?? 0;
      const discAmt = discType === 'percent'
        ? Math.round((subtotal * discVal) / 100 * 100) / 100
        : discVal;
      const totalCost = Math.max(0, subtotal - discAmt);

      const invoice = await prisma.invoice.create({
        data: {
          service_id,
          vehicle_id: service.vehicle_id,
          user_id: req.user!.userId,
          service_center_id: centreId ?? null,
          invoice_number: invoiceNumber,
          service_date: service.service_date,
          total_cost: new Prisma.Decimal(totalCost),
          labour_cost: new Prisma.Decimal(labourCost),
          items_cost: new Prisma.Decimal(itemsCost),
          discount_type: discType,
          discount_value: new Prisma.Decimal(discVal),
          discount_amount: new Prisma.Decimal(discAmt),
          payment_status: payment_status ?? 'unpaid',
          footer_text: footer_text ?? null,
          notes: notes ?? null,
        },
        include: INVOICE_INCLUDE,
      });

      // 7.8 — notify on invoice ready
      await createNotification({
        userId: req.user!.userId,
        type: 'invoice',
        title: 'Invoice Ready',
        body: `Invoice ${invoiceNumber} has been generated. Total: ₹${totalCost.toFixed(0)}.`,
        entityType: 'invoice',
        entityId: invoice.id,
      });

      res.status(201).json(invoice);
    } catch (error) {
      console.error(error);
      res.status(500).json({ error: 'Failed to create invoice' });
    }
  },

  // GET /api/invoices/service/:serviceId
  async getByServiceId(req: AuthRequest, res: Response) {
    try {
      const invoice = await prisma.invoice.findUnique({
        where: { service_id: req.params.serviceId },
        include: INVOICE_INCLUDE,
      });
      if (!invoice) return res.status(404).json({ error: 'Invoice not found' });
      res.json(invoice);
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch invoice' });
    }
  },

  // GET /api/invoices/:id
  async getById(req: AuthRequest, res: Response) {
    try {
      const invoice = await prisma.invoice.findUnique({
        where: { id: req.params.id },
        include: INVOICE_INCLUDE,
      });
      if (!invoice) return res.status(404).json({ error: 'Invoice not found' });
      res.json(invoice);
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch invoice' });
    }
  },

  // GET /api/invoices/my — list all invoices for the current user's vehicles
  async listMy(req: AuthRequest, res: Response) {
    try {
      const userId = req.user!.userId;
      const invoices = await prisma.invoice.findMany({
        where: { user_id: userId },
        include: INVOICE_INCLUDE,
        orderBy: { created_at: 'desc' },
      });
      res.json({ invoices });
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch invoices' });
    }
  },
};
