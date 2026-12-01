/// Represents an invoice or tax billing record generated for an Advertiser.
class InvoiceModel {
  final String id;
  final String advertiserId;
  final String invoiceNumber;
  final int amountMicros;
  final int taxMicros;
  final int totalMicros;
  final String status; // PAID, ISSUED, VOID
  final String period;
  final DateTime? createdAt;

  const InvoiceModel({
    required this.id,
    required this.advertiserId,
    required this.invoiceNumber,
    required this.amountMicros,
    required this.taxMicros,
    required this.totalMicros,
    required this.status,
    required this.period,
    this.createdAt,
  });

  double get amountRupees => amountMicros / 1000000.0;
  double get taxRupees => taxMicros / 1000000.0;
  double get totalRupees => totalMicros > 0 ? totalMicros / 1000000.0 : (amountMicros + taxMicros) / 1000000.0;

  bool get isPaid => status.toUpperCase() == 'PAID';

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final amt = json['amountMicros'] is int ? json['amountMicros'] : int.tryParse(json['amountMicros']?.toString() ?? '0') ?? 0;
    final tax = json['taxMicros'] is int ? json['taxMicros'] : int.tryParse(json['taxMicros']?.toString() ?? '0') ?? 0;
    final total = json['totalMicros'] is int ? json['totalMicros'] : int.tryParse(json['totalMicros']?.toString() ?? '0') ?? (amt + tax);

    return InvoiceModel(
      id: json['id']?.toString() ?? '',
      advertiserId: json['advertiserId']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'INV-${DateTime.now().millisecondsSinceEpoch}',
      amountMicros: amt,
      taxMicros: tax,
      totalMicros: total,
      status: json['status']?.toString().toUpperCase() ?? 'PAID',
      period: json['period']?.toString() ?? 'Monthly',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'advertiserId': advertiserId,
      'invoiceNumber': invoiceNumber,
      'amountMicros': amountMicros,
      'taxMicros': taxMicros,
      'totalMicros': totalMicros,
      'status': status,
      'period': period,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
