/// Represents one of the 12 core platform engines powering the Vistara Ad Serving network.
class PlatformEngineModel {
  final String id;
  final String name;
  final String description;
  final String tagline;
  final String status; // OPERATIONAL, DEGRADED, MAINTENANCE
  final int latencyMs;
  final int throughputRps;

  const PlatformEngineModel({
    required this.id,
    required this.name,
    required this.description,
    required this.tagline,
    required this.status,
    required this.latencyMs,
    required this.throughputRps,
  });

  bool get isOperational => status.toUpperCase() == 'OPERATIONAL';

  factory PlatformEngineModel.fromJson(Map<String, dynamic> json) {
    return PlatformEngineModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Engine',
      description: json['description']?.toString() ?? '',
      tagline: json['tagline']?.toString() ?? '',
      status: json['status']?.toString().toUpperCase() ?? 'OPERATIONAL',
      latencyMs: json['latencyMs'] is int ? json['latencyMs'] : int.tryParse(json['latencyMs']?.toString() ?? '0') ?? 0,
      throughputRps: json['throughputRps'] is int ? json['throughputRps'] : int.tryParse(json['throughputRps']?.toString() ?? '0') ?? 0,
    );
  }
}
