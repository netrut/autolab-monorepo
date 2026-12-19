import 'vehicle_service_model.dart';

class ServiceCentreInfo {
  final String id;
  final String name;
  final String? phone;
  final String? address;
  final String? city;
  final String? state;
  final String? tradeName;
  final String? ownerName;
  final String? gstNumber;

  const ServiceCentreInfo({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.city,
    this.state,
    this.tradeName,
    this.ownerName,
    this.gstNumber,
  });

  factory ServiceCentreInfo.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as Map<String, dynamic>?;
    return ServiceCentreInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      tradeName: details?['trade_name'] as String?,
      ownerName: details?['owner_name'] as String?,
      gstNumber: details?['gst_number'] as String?,
    );
  }

  String get displayName => tradeName?.isNotEmpty == true ? tradeName! : name;
}

class InvoiceModel {
  final String id;
  final String serviceId;
  final String vehicleId;
  final String userId;
  final String? serviceCenterId;
  final String invoiceNumber;
  final DateTime serviceDate;
  final double totalCost;
  final double labourCost;
  final double itemsCost;
  final String discountType;
  final double discountValue;
  final double discountAmount;
  final String paymentStatus;
  final double amountReceived;
  final String? footerText;
  final String? notes;
  final DateTime? createdAt;
  final VehicleServiceModel? service;
  final ServiceCentreInfo? serviceCentreInfo;

  const InvoiceModel({
    required this.id,
    required this.serviceId,
    required this.vehicleId,
    required this.userId,
    this.serviceCenterId,
    required this.invoiceNumber,
    required this.serviceDate,
    required this.totalCost,
    required this.labourCost,
    required this.itemsCost,
    this.discountType = 'amount',
    this.discountValue = 0,
    this.discountAmount = 0,
    this.paymentStatus = 'unpaid',
    this.amountReceived = 0,
    this.footerText,
    this.notes,
    this.createdAt,
    this.service,
    this.serviceCentreInfo,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) => InvoiceModel(
        id: json['id'] as String,
        serviceId: json['service_id'] as String,
        vehicleId: json['vehicle_id'] as String,
        userId: json['user_id'] as String,
        serviceCenterId: json['service_center_id'] as String?,
        invoiceNumber: json['invoice_number'] as String,
        serviceDate: DateTime.parse(json['service_date'] as String),
        totalCost: double.tryParse(json['total_cost']?.toString() ?? '0') ?? 0,
        labourCost: double.tryParse(json['labour_cost']?.toString() ?? '0') ?? 0,
        itemsCost: double.tryParse(json['items_cost']?.toString() ?? '0') ?? 0,
        discountType: json['discount_type'] as String? ?? 'amount',
        discountValue: double.tryParse(json['discount_value']?.toString() ?? '0') ?? 0,
        discountAmount: double.tryParse(json['discount_amount']?.toString() ?? '0') ?? 0,
        paymentStatus: json['payment_status'] as String? ?? 'unpaid',
        amountReceived: double.tryParse(json['amount_received']?.toString() ?? '0') ?? 0,
        footerText: json['footer_text'] as String?,
        notes: json['notes'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
        service: json['service'] != null
            ? VehicleServiceModel.fromJson(json['service'] as Map<String, dynamic>)
            : null,
        serviceCentreInfo: json['service_centre_info'] != null
            ? ServiceCentreInfo.fromJson(json['service_centre_info'] as Map<String, dynamic>)
            : null,
      );
}
