/// Represents an individual advertising unit / slot embedded on a verified Property.
/// Standard IAB display sizes (e.g. 728x90, 300x250) and floor pricing are configured here.
class PlacementModel {
  final String id;
  final String propertyId;
  final String name;
  final String format; // BANNER, NATIVE, INTERSTITIAL, REWARDED
  final int width;
  final int height;
  final int floorCpmMicros;
  final String status; // ACTIVE, PAUSED
  final DateTime? createdAt;

  const PlacementModel({
    required this.id,
    required this.propertyId,
    required this.name,
    required this.format,
    required this.width,
    required this.height,
    required this.floorCpmMicros,
    required this.status,
    this.createdAt,
  });

  /// Floor CPM price in INR (e.g. ₹50.00 CPM)
  double get floorCpmRupees => floorCpmMicros / 1000000.0;

  String get dimensionsLabel => '${width}x$height';

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory PlacementModel.fromJson(Map<String, dynamic> json) {
    return PlacementModel(
      id: json['id']?.toString() ?? '',
      propertyId: json['propertyId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Ad Placement Slot',
      format: json['format']?.toString().toUpperCase() ?? 'BANNER',
      width: json['width'] is int ? json['width'] : int.tryParse(json['width']?.toString() ?? '300') ?? 300,
      height: json['height'] is int ? json['height'] : int.tryParse(json['height']?.toString() ?? '250') ?? 250,
      floorCpmMicros: json['floorCpmMicros'] is int
          ? json['floorCpmMicros']
          : int.tryParse(json['floorCpmMicros']?.toString() ?? '10000000') ?? 10000000,
      status: json['status']?.toString().toUpperCase() ?? 'ACTIVE',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyId': propertyId,
      'name': name,
      'format': format,
      'width': width,
      'height': height,
      'floorCpmMicros': floorCpmMicros,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

/// Represents the ready-to-embed integration code snippets for an ad placement.
class PlacementCodeModel {
  final String placementId;
  final String jsTagSnippet;
  final String directHtmlSnippet;
  final String flutterSdkSnippet;
  final String restCurlSnippet;

  const PlacementCodeModel({
    required this.placementId,
    required this.jsTagSnippet,
    required this.directHtmlSnippet,
    required this.flutterSdkSnippet,
    required this.restCurlSnippet,
  });

  factory PlacementCodeModel.fromJson(Map<String, dynamic> json) {
    return PlacementCodeModel(
      placementId: json['placementId']?.toString() ?? '',
      jsTagSnippet: json['jsTagSnippet']?.toString() ?? '',
      directHtmlSnippet: json['directHtmlSnippet']?.toString() ?? '',
      flutterSdkSnippet: json['flutterSdkSnippet']?.toString() ?? '',
      restCurlSnippet: json['restCurlSnippet']?.toString() ?? '',
    );
  }
}
