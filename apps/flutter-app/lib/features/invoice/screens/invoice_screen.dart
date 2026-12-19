import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_client.dart';
import '../../../core/models/invoice_model.dart';
import '../../../core/providers/options_provider.dart';
import '../../../shared/widgets/app_loader.dart';

class InvoiceScreen extends StatefulWidget {
  final String serviceId;
  const InvoiceScreen({super.key, required this.serviceId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final _api = ApiClient();
  InvoiceModel? _invoice;
  bool _loading = true;
  bool _actionLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _api.get('/api/invoices/service/${widget.serviceId}');
      setState(() {
        _invoice = InvoiceModel.fromJson(res.data as Map<String, dynamic>);
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── PDF generation ───────────────────────────────────────────────────────

  Future<void> _downloadPdf() async {
    if (_actionLoading) return;
    setState(() => _actionLoading = true);
    try {
      final inv = _invoice!;
      final svc = inv.service;
      final options = context.read<OptionsProvider>();

      final regular = await PdfGoogleFonts.notoSansRegular();
      final bold = await PdfGoogleFonts.notoSansBold();

      final doc = pw.Document();
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) {
          final subtotal = inv.itemsCost + inv.labourCost;
          final sc = inv.serviceCentreInfo;
          final scName = sc?.displayName ?? options.serviceCentreName;
          final scAddress = [sc?.address, sc?.city, sc?.state]
              .where((v) => v != null && v.isNotEmpty)
              .join(', ');
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(scName,
                          style: pw.TextStyle(
                              font: bold,
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 2),
                      pw.Text('Invoice Details',
                          style: pw.TextStyle(
                              font: regular,
                              fontSize: 10,
                              color: PdfColors.grey600)),
                      if (scAddress.isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(scAddress,
                            style: pw.TextStyle(
                                font: regular,
                                fontSize: 9,
                                color: PdfColors.grey600)),
                      ],
                      if (sc?.phone != null) ...[
                        pw.SizedBox(height: 1),
                        pw.Text('Ph: ${sc!.phone}',
                            style: pw.TextStyle(
                                font: regular,
                                fontSize: 9,
                                color: PdfColors.grey600)),
                      ],
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE',
                          style: pw.TextStyle(
                              font: bold,
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text(inv.invoiceNumber,
                          style: pw.TextStyle(font: regular, fontSize: 11)),
                      pw.Text(
                          'Date: ${DateFormat('dd MMM yyyy').format(inv.serviceDate)}',
                          style: pw.TextStyle(font: regular, fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(thickness: 0.5),
              pw.SizedBox(height: 10),

              // Vehicle + Service Centre
              if (svc != null) ...[
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Vehicle Details',
                              style: pw.TextStyle(
                                  font: bold,
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 4),
                          pw.Text(
                              '${svc.vehicleBrand ?? ''} ${svc.vehicleModel ?? ''}'
                                  .trim(),
                              style: pw.TextStyle(font: regular, fontSize: 10)),
                          if (svc.registrationNumber != null)
                            pw.Text('Reg: ${svc.registrationNumber}',
                                style:
                                    pw.TextStyle(font: regular, fontSize: 10)),
                          pw.Text(
                              'Type: ${svc.serviceType[0].toUpperCase()}${svc.serviceType.substring(1)}',
                              style: pw.TextStyle(font: regular, fontSize: 10)),
                          if (svc.odometerKm != null)
                            pw.Text(
                                'Odometer: ${svc.odometerKm!.toStringAsFixed(0)} km',
                                style:
                                    pw.TextStyle(font: regular, fontSize: 10)),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 20),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Service Centre',
                              style: pw.TextStyle(
                                  font: bold,
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 4),
                          pw.Text(scName,
                              style: pw.TextStyle(font: regular, fontSize: 10)),
                          if (scAddress.isNotEmpty)
                            pw.Text(scAddress,
                                style: pw.TextStyle(
                                    font: regular,
                                    fontSize: 9,
                                    color: PdfColors.grey700)),
                          if (sc?.phone != null)
                            pw.Text('Ph: ${sc!.phone}',
                                style: pw.TextStyle(
                                    font: regular,
                                    fontSize: 9,
                                    color: PdfColors.grey700)),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),
              ],

              // Items table
              if (svc != null && svc.items.isNotEmpty) ...[
                pw.Table(
                  border:
                      pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(0.6),
                    1: const pw.FlexColumnWidth(3.5),
                    2: const pw.FlexColumnWidth(1.5),
                    3: const pw.FlexColumnWidth(0.8),
                    4: const pw.FlexColumnWidth(1.8),
                    5: const pw.FlexColumnWidth(1.8),
                  },
                  children: [
                    pw.TableRow(
                      decoration:
                          const pw.BoxDecoration(color: PdfColors.grey200),
                      children: [
                        _cell('Sr.', font: bold, isBold: true, center: true),
                        _cell('Description', font: bold, isBold: true),
                        _cell('Status', font: bold, isBold: true),
                        _cell('Qty', font: bold, isBold: true, center: true),
                        _cell('Unit Price',
                            font: bold, isBold: true, right: true),
                        _cell('Amount', font: bold, isBold: true, right: true),
                      ],
                    ),
                    ...svc.items.asMap().entries.map((e) {
                      final idx = e.key + 1;
                      final item = e.value;
                      final amount = item.quantity * item.cost;
                      final desc = item.itemName +
                          (item.notes != null && item.notes!.isNotEmpty
                              ? '\n${item.notes}'
                              : '');
                      return pw.TableRow(children: [
                        _cell('$idx', font: regular, center: true),
                        _cell(desc, font: regular),
                        _cell(item.status, font: regular),
                        _cell('${item.quantity}', font: regular, center: true),
                        _cell('₹${item.cost.toStringAsFixed(2)}',
                            font: regular, right: true),
                        _cell('₹${amount.toStringAsFixed(2)}',
                            font: regular, right: true),
                      ]);
                    }),
                  ],
                ),
                pw.SizedBox(height: 12),
              ],

              // Cost summary
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.SizedBox(
                  width: 220,
                  child: pw.Column(
                    children: [
                      _summaryRow('Items Subtotal',
                          '₹${inv.itemsCost.toStringAsFixed(2)}',
                          font: regular),
                      _summaryRow(
                          'Labour', '₹${inv.labourCost.toStringAsFixed(2)}',
                          font: regular),
                      if (inv.discountAmount > 0) ...[
                        pw.Divider(thickness: 0.5),
                        _summaryRow(
                            'Subtotal', '₹${subtotal.toStringAsFixed(2)}',
                            font: regular),
                        _summaryRow(
                          inv.discountType == 'percent'
                              ? 'Discount (${inv.discountValue.toStringAsFixed(0)}%)'
                              : 'Discount',
                          '- ₹${inv.discountAmount.toStringAsFixed(2)}',
                          font: regular,
                          color: PdfColors.red700,
                        ),
                      ],
                      pw.Divider(thickness: 0.5),
                      _summaryRow(
                          'TOTAL', '₹${inv.totalCost.toStringAsFixed(2)}',
                          font: bold, isBold: true),
                      pw.SizedBox(height: 4),
                      _summaryRow(
                          'Amount Received', '₹${inv.amountReceived.toStringAsFixed(2)}',
                          font: regular),
                      pw.Divider(thickness: 0.5),
                      _summaryRow(
                          'Balance Due',
                          '₹${(inv.totalCost - inv.amountReceived).clamp(0, double.infinity).toStringAsFixed(2)}',
                          font: bold,
                          isBold: true,
                          color: (inv.totalCost - inv.amountReceived) > 0
                              ? PdfColors.red700
                              : PdfColors.green700),
                    ],
                  ),
                ),
              ),

              pw.Spacer(),
              pw.Divider(thickness: 0.5),
              pw.SizedBox(height: 6),
              // Terms & Conditions
              pw.Text('Terms & Conditions',
                  style: pw.TextStyle(
                      font: bold,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text(
                'Payment must be made within the due date. Late payments may incur additional charges. All services are subject to our standard terms and conditions.',
                style: pw.TextStyle(
                    font: regular, fontSize: 8, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 8),
              // Notes
              pw.Text('Notes',
                  style: pw.TextStyle(
                      font: bold,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text(
                'Thank you for choosing $scName for your vehicle needs. For any queries regarding this invoice, please contact our service centre.',
                style: pw.TextStyle(
                    font: regular, fontSize: 8, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                inv.footerText ?? options.invoiceFooterText,
                style: pw.TextStyle(
                    font: regular,
                    fontSize: 8,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey500),
              ),
            ],
          );
        },
      ));

      await Printing.layoutPdf(
          onLayout: (_) async => doc.save(), name: '${inv.invoiceNumber}.pdf');
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  pw.Widget _cell(String text,
      {required pw.Font font,
      bool isBold = false,
      bool right = false,
      bool center = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(text,
          textAlign: right
              ? pw.TextAlign.right
              : center
                  ? pw.TextAlign.center
                  : pw.TextAlign.left,
          style: pw.TextStyle(
              font: font,
              fontSize: 9,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
    );
  }

  pw.Widget _summaryRow(String label, String value,
      {required pw.Font font, bool isBold = false, PdfColor? color}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                font: font,
                fontSize: 10,
                color: color,
                fontWeight:
                    isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value,
            style: pw.TextStyle(
                font: font,
                fontSize: 10,
                color: color,
                fontWeight:
                    isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  // ── WhatsApp share ───────────────────────────────────────────────────────

  Future<void> _shareWhatsApp() async {
    if (_actionLoading) return;
    setState(() => _actionLoading = true);
    try {
      final inv = _invoice!;
      final svc = inv.service;
      final options = context.read<OptionsProvider>();

      final vehicle = svc != null
          ? '${svc.vehicleBrand ?? ''} ${svc.vehicleModel ?? ''}'
              '${svc.registrationNumber != null ? ' (${svc.registrationNumber})' : ''}'
          : '';

      final invoiceLink =
          'https://autolab-website.vercel.app/invoice/${inv.id}/';

      final msg = Uri.encodeComponent(
        '🔧 *Service Invoice — ${options.serviceCentreName}*\n\n'
        '📋 Invoice: ${inv.invoiceNumber}\n'
        '🚗 Vehicle: $vehicle\n'
        '📅 Date: ${DateFormat('dd MMM yyyy').format(inv.serviceDate)}\n'
        '💰 Total: ₹${inv.totalCost.toStringAsFixed(0)}\n\n'
        '🔗 View Invoice: $invoiceLink\n\n'
        '${options.invoiceFooterText}',
      );

      final url = Uri.parse('https://wa.me/?text=$msg');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not open WhatsApp')));
        }
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: AppLoader(size: 120));

    if (_error != null || _invoice == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: Color(0xFFBDBDBD)),
              const SizedBox(height: 12),
              Text('Failed to load invoice',
                  style: GoogleFonts.poppins(color: const Color(0xFF7A7A7A))),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final inv = _invoice!;
    final svc = inv.service;
    final options = context.watch<OptionsProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text('Invoice',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black)),
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.black),
            tooltip: 'Download PDF',
            onPressed: _downloadPdf,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black),
            tooltip: 'Share via WhatsApp',
            onPressed: _shareWhatsApp,
          ),
        ],
      ),
      body: AppLoaderOverlay(
        loading: _actionLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Invoice header card ────────────────────────────────────
              _card(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            inv.serviceCentreInfo?.displayName ??
                                options.serviceCentreName,
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5)),
                        Text('Invoice Details',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: const Color(0xFF7A7A7A))),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(inv.invoiceNumber,
                            style: GoogleFonts.poppins(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(DateFormat('dd MMM yyyy').format(inv.serviceDate),
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: const Color(0xFF7A7A7A))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Vehicle details ────────────────────────────────────────
              if (svc != null) ...[
                _sectionLabel('Vehicle Details'),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(
                          Icons.directions_car_outlined,
                          '${svc.vehicleBrand ?? ''} ${svc.vehicleModel ?? ''}'
                              .trim()),
                      if (svc.registrationNumber != null)
                        _infoRow(Icons.pin_outlined, svc.registrationNumber!),
                      _infoRow(Icons.build_outlined,
                          '${svc.serviceType[0].toUpperCase()}${svc.serviceType.substring(1)} Service'),
                      _infoRow(Icons.calendar_today_outlined,
                          DateFormat('dd MMM yyyy').format(svc.serviceDate)),
                      if (svc.odometerKm != null)
                        _infoRow(Icons.speed_outlined,
                            '${svc.odometerKm!.toStringAsFixed(0)} km'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // ── Service items ──────────────────────────────────────────
              if (svc != null && svc.items.isNotEmpty) ...[
                _sectionLabel('Service Items'),
                _card(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      // Table header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8F8F8),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                                flex: 4,
                                child: Text('Item',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600))),
                            Expanded(
                                flex: 2,
                                child: Text('Status',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600))),
                            Text('Qty',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(width: 12),
                            Text('Amount',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      ...svc.items.asMap().entries.map((e) {
                        final i = e.value;
                        final isLast = e.key == svc.items.length - 1;
                        final amount = i.quantity * i.cost;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : const Border(
                                    bottom:
                                        BorderSide(color: Color(0xFFF0F0F0))),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(i.itemName,
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500)),
                                    Text(
                                      '₹${i.cost.toStringAsFixed(0)} × ${i.quantity}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: const Color(0xFF9E9E9E)),
                                    ),
                                    if (i.notes != null && i.notes!.isNotEmpty)
                                      Text(i.notes!,
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: const Color(0xFF9E9E9E))),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        _statusColor(i.status).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(i.status,
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: _statusColor(i.status))),
                                ),
                              ),
                              Text('${i.quantity}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: const Color(0xFF7A7A7A))),
                              const SizedBox(width: 12),
                              Text(
                                amount > 0
                                    ? '₹${amount.toStringAsFixed(0)}'
                                    : '—',
                                style: GoogleFonts.poppins(
                                    fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // ── Cost summary ───────────────────────────────────────────
              _sectionLabel('Cost Summary'),
              _card(
                child: Column(
                  children: [
                    _costRow('Items Subtotal',
                        '₹${inv.itemsCost.toStringAsFixed(0)}'),
                    const SizedBox(height: 8),
                    _costRow('Labour', '₹${inv.labourCost.toStringAsFixed(0)}'),
                    if (inv.discountAmount > 0) ...[
                      const SizedBox(height: 8),
                      _costRow(
                        inv.discountType == 'percent'
                            ? 'Discount (${inv.discountValue.toStringAsFixed(0)}%)'
                            : 'Discount',
                        '- ₹${inv.discountAmount.toStringAsFixed(0)}',
                        color: const Color(0xFFE53935),
                      ),
                    ],
                    const Divider(height: 20),
                    _costRow('TOTAL', '₹${inv.totalCost.toStringAsFixed(0)}',
                        bold: true, large: true),
                    const SizedBox(height: 8),
                    _costRow('Amount Received', '₹${inv.amountReceived.toStringAsFixed(0)}'),
                    const SizedBox(height: 4),
                    _costRow(
                      'Balance Due',
                      '₹${(inv.totalCost - inv.amountReceived).clamp(0, double.infinity).toStringAsFixed(0)}',
                      bold: true,
                      color: (inv.totalCost - inv.amountReceived) > 0
                          ? const Color(0xFFE53935)
                          : const Color(0xFF2F9E56),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Footer ─────────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF2F7DE1).withOpacity(0.2)),
                ),
                child: Text(
                  inv.footerText ?? options.invoiceFooterText,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF2F7DE1)),
                ),
              ),
              const SizedBox(height: 24),

              // ── Action buttons ─────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _downloadPdf,
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: Text('Download PDF',
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1B1F26),
                        side: const BorderSide(color: Color(0xFF1B1F26)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _shareWhatsApp,
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text('Share WhatsApp',
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F1F1F))),
      );

  Widget _infoRow(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Icon(icon, size: 15, color: const Color(0xFF7A7A7A)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: const Color(0xFF3A3A3A))),
            ),
          ],
        ),
      );

  Widget _costRow(String label, String value,
      {bool bold = false, bool large = false, Color? color}) {
    final size = large ? 15.0 : 13.0;
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: size,
                fontWeight: weight,
                color: color ?? const Color(0xFF3A3A3A))),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: size,
                fontWeight: weight,
                color: color ?? const Color(0xFF1F1F1F))),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Changed':
        return const Color(0xFF2F7DE1);
      case 'Replaced':
        return const Color(0xFF7B61FF);
      case 'Repaired':
        return const Color(0xFFDA8A1D);
      case 'Good':
        return const Color(0xFF2F9E56);
      case 'Needs Attention':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
