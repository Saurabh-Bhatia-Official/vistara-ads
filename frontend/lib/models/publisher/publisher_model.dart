/// Represents a registered Publisher profile in the Vistara Ads Network.
class PublisherModel {
  final String id;
  final String userId;
  final String companyName;
  final String? taxId;
  final String? paymentDetails;
  final String? apiToken;
  final DateTime? createdAt;

  const PublisherModel({
    required this.id,
    required this.userId,
    required this.companyName,
    this.taxId,
    this.paymentDetails,
    this.apiToken,
    this.createdAt,
  });

  factory PublisherModel.fromJson(Map<String, dynamic> json) {
    return PublisherModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? 'Publisher Organization',
      taxId: json['taxId']?.toString(),
      paymentDetails: json['paymentDetails']?.toString(),
      apiToken: json['apiToken']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'companyName': companyName,
      'taxId': taxId,
      'paymentDetails': paymentDetails,
      'apiToken': apiToken,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
