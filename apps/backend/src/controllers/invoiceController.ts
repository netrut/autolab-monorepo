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

async function attachServiceCentre(invoice: any) {
  if (!invoice?.service_center_id) return invoice;
  try {
    const sc = await prisma.serviceCenter.findUnique({
      where: { id: invoice.service_center_id },
      select: {
        id: true, name: true, phone: true, address: true, city: true, state: true,
        details: {
          select: { trade_name: true, owner_name: true, gst_number: true },
        },
      },
    });
    return { ...invoice, service_centre_info: sc ?? null };
  } catch { return invoice; }
}

export const invoiceController = {

  // POST /api/invoices — create or refresh invoice snapshot from service record
  async create(req: AuthRequest, res: Response) {
    try {
      const { service_id, footer_text } = req.body as {
        service_id: string;
        footer_text?: string;
      };

      if (!service_id) {
        return res.status(400).json({ error: 'service_id is required' });
      }

      // Fetch service record — it is the source of truth for all financials
      const service = await prisma.vehicleService.findUnique({
        where: { id: service_id },
        include: { items: true },
      });
      if (!service) {
        return res.status(404).json({ error: 'Service record not found' });
      }

      const itemsCost = service.items.reduce(
        (sum, i) => sum + Number(i.cost ?? 0) * (i.quantity ?? 1), 0
      );
      const labourCost     = Number(service.labour_cost ?? 0);
      const discountType   = service.discount_type ?? 'amount';
      const discountValue  = Number(service.discount_value ?? 0);
      const discountAmount = Number(service.discount_amount ?? 0);
      const totalCost      = Number(service.total_cost ?? 0);
      const paymentStatus  = service.payment_status ?? 'unpaid';
      const amountReceived = Number((service as any).amount_received ?? 0);

      // If invoice already exists — update it as a fresh snapshot
      const existing = await prisma.invoice.findUnique({ where: { service_id } });
      if (existing) {
        const updated = await prisma.invoice.update({
          where: { service_id },
          data: {
            items_cost:       new Prisma.Decimal(itemsCost),
            labour_cost:      new Prisma.Decimal(labourCost),
            discount_type:    discountType,
            discount_value:   new Prisma.Decimal(discountValue),
            discount_amount:  new Prisma.Decimal(discountAmount),
            payment_status:   paymentStatus,
            amount_received:  new Prisma.Decimal(amountReceived),
            total_cost:       new Prisma.Decimal(totalCost),
            footer_text:      footer_text ?? existing.footer_text,
          },
          include: INVOICE_INCLUDE,
        });
        return res.json(await attachServiceCentre(updated));
      }

      // Generate invoice number
      const year = new Date().getFullYear();
      const centreId = service.service_center_id;
      let prefix = 'INV';
      if (centreId) {
        const centre = await prisma.serviceCenter.findUnique({ where: { id: centreId }, select: { name: true } });
        if (centre) prefix = centre.name.split(' ').map((w: string) => w[0]).join('').toUpperCase().slice(0, 3);
      }
      const count = await prisma.invoice.count({ where: centreId ? { service_center_id: centreId } : {} });
      const invoiceNumber = `${prefix}-${year}-${String(count + 1).padStart(4, '0')}`;

      const invoice = await prisma.invoice.create({
        data: {
          service_id,
          vehicle_id:      service.vehicle_id,
          user_id:         req.user!.userId,
          service_center_id: centreId ?? null,
          invoice_number:  invoiceNumber,
          service_date:    service.service_date,
          items_cost:      new Prisma.Decimal(itemsCost),
          labour_cost:     new Prisma.Decimal(labourCost),
          discount_type:   discountType,
          discount_value:  new Prisma.Decimal(discountValue),
          discount_amount: new Prisma.Decimal(discountAmount),
          payment_status:   paymentStatus,
          amount_received:  new Prisma.Decimal(amountReceived),
          total_cost:       new Prisma.Decimal(totalCost),
          footer_text:      footer_text ?? null,
        },
        include: INVOICE_INCLUDE,
      });

      await createNotification({
        userId: req.user!.userId,
        type: 'invoice',
        title: 'Invoice Ready',
        body: `Invoice ${invoiceNumber} has been generated. Total: ₹${totalCost.toFixed(0)}.`,
        entityType: 'invoice',
        entityId: invoice.id,
      });

      res.status(201).json(await attachServiceCentre(invoice));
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
      res.json(await attachServiceCentre(invoice));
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
      res.json(await attachServiceCentre(invoice));
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch invoice' });
    }
  },

  // GET /api/invoices/my
  async listMy(req: AuthRequest, res: Response) {
    try {
      const invoices = await prisma.invoice.findMany({
        where: { user_id: req.user!.userId },
        include: INVOICE_INCLUDE,
        orderBy: { created_at: 'desc' },
      });
      res.json({ invoices });
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch invoices' });
    }
  },
};
