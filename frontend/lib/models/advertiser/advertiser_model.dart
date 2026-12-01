/// Represents an Advertiser profile in the Vistara Ads Network.
class AdvertiserModel {
  final String id;
  final String userId;
  final String companyName;
  final String? taxId;
  final int walletBalanceMicros;
  final int creditLimitMicros;
  final String status; // ACTIVE, SUSPENDED
  final DateTime? createdAt;

  const AdvertiserModel({
    required this.id,
    required this.userId,
    required this.companyName,
    this.taxId,
    required this.walletBalanceMicros,
    required this.creditLimitMicros,
    required this.status,
    this.createdAt,
  });

  double get walletBalanceRupees => walletBalanceMicros / 1000000.0;
  double get creditLimitRupees => creditLimitMicros / 1000000.0;

  factory AdvertiserModel.fromJson(Map<String, dynamic> json) {
    return AdvertiserModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? 'Advertiser Account',
      taxId: json['taxId']?.toString() ?? json['billingProfile']?.toString(),
      walletBalanceMicros: json['balanceMicros'] is int
          ? json['balanceMicros']
          : (json['walletBalanceMicros'] is int
              ? json['walletBalanceMicros']
              : int.tryParse((json['balanceMicros'] ?? json['walletBalanceMicros'])?.toString() ?? '0') ?? 0),
      creditLimitMicros: json['reservedMicros'] is int
          ? json['reservedMicros']
          : (json['creditLimitMicros'] is int
              ? json['creditLimitMicros']
              : int.tryParse((json['reservedMicros'] ?? json['creditLimitMicros'])?.toString() ?? '0') ?? 0),
      status: json['status']?.toString().toUpperCase() ?? 'ACTIVE',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'companyName': companyName,
      'taxId': taxId,
      'walletBalanceMicros': walletBalanceMicros,
      'creditLimitMicros': creditLimitMicros,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
