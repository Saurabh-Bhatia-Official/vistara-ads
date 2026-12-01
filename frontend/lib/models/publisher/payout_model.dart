/// Represents a registered payout method (Bank Account or UPI) for a Publisher.
class PayoutMethodModel {
  final String id;
  final String publisherId;
  final String type; // BANK_TRANSFER, UPI
  final String accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final String? upiId;
  final bool isDefault;

  const PayoutMethodModel({
    required this.id,
    required this.publisherId,
    required this.type,
    required this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.upiId,
    this.isDefault = false,
  });

  bool get isBank => type.toUpperCase() == 'BANK_TRANSFER';
  bool get isUpi => type.toUpperCase() == 'UPI';

  factory PayoutMethodModel.fromJson(Map<String, dynamic> json) {
    return PayoutMethodModel(
      id: json['id']?.toString() ?? '',
      publisherId: json['publisherId']?.toString() ?? '',
      type: json['type']?.toString().toUpperCase() ?? 'BANK_TRANSFER',
      accountHolderName: json['accountHolderName']?.toString() ?? json['holder']?.toString() ?? 'Account Holder',
      accountNumber: json['accountNumber']?.toString(),
      ifscCode: json['ifscCode']?.toString() ?? json['ifsc']?.toString(),
      upiId: json['upiId']?.toString(),
      isDefault: json['isDefault'] == true,
    );
  }
}

/// Represents a withdrawal request by a Publisher to transfer finalized earnings.
class WithdrawalModel {
  final String id;
  final String publisherId;
  final int amountMicros;
  final String status; // REQUESTED, APPROVED, PAID, REJECTED
  final String? paymentReference;
  final DateTime? requestedAt;
  final DateTime? processedAt;

  const WithdrawalModel({
    required this.id,
    required this.publisherId,
    required this.amountMicros,
    required this.status,
    this.paymentReference,
    this.requestedAt,
    this.processedAt,
  });

  double get amountRupees => amountMicros / 1000000.0;

  factory WithdrawalModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalModel(
      id: json['id']?.toString() ?? '',
      publisherId: json['publisherId']?.toString() ?? '',
      amountMicros: json['amountMicros'] is int
          ? json['amountMicros']
          : int.tryParse(json['amountMicros']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString().toUpperCase() ?? 'REQUESTED',
      paymentReference: json['paymentReference']?.toString(),
      requestedAt: json['requestedAt'] != null ? DateTime.tryParse(json['requestedAt'].toString()) : null,
      processedAt: json['processedAt'] != null ? DateTime.tryParse(json['processedAt'].toString()) : null,
    );
  }
}
