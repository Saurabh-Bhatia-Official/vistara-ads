/// Represents an individual advertisement creative (Banner, Native, Interstitial) belonging to a Campaign.
class CreativeModel {
  final String id;
  final String campaignId;
  final String name;
  final String format; // BANNER, NATIVE, INTERSTITIAL
  final int width;
  final int height;
  final String? imageUrl;
  final String? title;
  final String? description;
  final String landingUrl;
  final String status; // PENDING_REVIEW, APPROVED, REJECTED
  final DateTime? createdAt;

  const CreativeModel({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.format,
    required this.width,
    required this.height,
    this.imageUrl,
    this.title,
    this.description,
    required this.landingUrl,
    required this.status,
    this.createdAt,
  });

  String get dimensionsLabel => '${width}x$height';
  bool get isApproved => status.toUpperCase() == 'APPROVED';
  bool get isPending => status.toUpperCase() == 'PENDING_REVIEW';

  factory CreativeModel.fromJson(Map<String, dynamic> json) {
    return CreativeModel(
      id: json['id']?.toString() ?? '',
      campaignId: json['campaignId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Creative Asset',
      format: json['format']?.toString().toUpperCase() ?? 'BANNER',
      width: json['width'] is int ? json['width'] : int.tryParse(json['width']?.toString() ?? '300') ?? 300,
      height: json['height'] is int ? json['height'] : int.tryParse(json['height']?.toString() ?? '250') ?? 250,
      imageUrl: json['imageUrl']?.toString(),
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      landingUrl: json['landingUrl']?.toString() ?? 'https://example.com',
      status: json['status']?.toString().toUpperCase() ?? 'APPROVED',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campaignId': campaignId,
      'name': name,
      'format': format,
      'width': width,
      'height': height,
      'imageUrl': imageUrl,
      'title': title,
      'description': description,
      'landingUrl': landingUrl,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
