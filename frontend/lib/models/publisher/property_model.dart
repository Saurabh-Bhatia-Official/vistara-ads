/// Represents a digital property (Website or Mobile App) registered by a Publisher.
/// Advertisements are served exclusively to verified properties in the Vistara Ads Network.
class PropertyModel {
  final String id;
  final String publisherId;
  final String name;
  final String type; // WEBSITE, APP / MOBILE_APP
  final String domainOrBundle;
  final String verificationToken;
  final String verificationStatus; // PENDING, VERIFIED, REJECTED
  final String? verificationMethod; // DNS_TXT, META_TAG, HOSTED_FILE, SDK_KEY
  final DateTime? createdAt;

  const PropertyModel({
    required this.id,
    required this.publisherId,
    required this.name,
    required this.type,
    required this.domainOrBundle,
    required this.verificationToken,
    required this.verificationStatus,
    this.verificationMethod,
    this.createdAt,
  });

  bool get isVerified => verificationStatus.toUpperCase() == 'VERIFIED';
  bool get isWebsite => type.toUpperCase() == 'WEBSITE';
  bool get isMobileApp => !isWebsite;

  /// Returns the standard IAB authorized digital sellers line required for ads.txt compliance
  String adsTxtEntry(String publisherIdentifier) =>
      'vistara.io, $publisherIdentifier, DIRECT, f08c47fec0942fa0';

  /// Standard DNS TXT record for domain verification
  String get dnsTxtRecord => 'vistara-site-verification=$verificationToken';

  /// Standard HTML meta tag for site ownership verification
  String get htmlMetaTag => '<meta name="vistara-site-verification" content="$verificationToken">';

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id']?.toString() ?? '',
      publisherId: json['publisherId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Property',
      type: json['type']?.toString().toUpperCase() ?? 'WEBSITE',
      domainOrBundle: json['domainOrBundle']?.toString() ?? '',
      verificationToken: json['verificationToken']?.toString() ?? '',
      verificationStatus: json['verificationStatus']?.toString().toUpperCase() ?? 'PENDING',
      verificationMethod: json['verificationMethod']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'publisherId': publisherId,
      'name': name,
      'type': type,
      'domainOrBundle': domainOrBundle,
      'verificationToken': verificationToken,
      'verificationStatus': verificationStatus,
      'verificationMethod': verificationMethod,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
