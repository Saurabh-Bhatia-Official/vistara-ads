/// Represents a Conversion Action and Postback endpoint configured by an Advertiser.
class ConversionActionModel {
  final String id;
  final String advertiserId;
  final String name;
  final String category; // PURCHASE, SIGN_UP, LEAD, PAGE_VIEW
  final String postbackUrl;
  final DateTime? createdAt;

  const ConversionActionModel({
    required this.id,
    required this.advertiserId,
    required this.name,
    required this.category,
    required this.postbackUrl,
    this.createdAt,
  });

  factory ConversionActionModel.fromJson(Map<String, dynamic> json) {
    return ConversionActionModel(
      id: json['id']?.toString() ?? '',
      advertiserId: json['advertiserId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Conversion Goal',
      category: json['category']?.toString().toUpperCase() ?? 'PURCHASE',
      postbackUrl: json['postbackUrl']?.toString() ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'advertiserId': advertiserId,
      'name': name,
      'category': category,
      'postbackUrl': postbackUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
