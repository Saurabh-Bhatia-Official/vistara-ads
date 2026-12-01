/// Represents real-time unfinalized and finalized earnings for a Publisher.
class PublisherEarningsModel {
  final int estimatedEarningsMicros;
  final int finalizedEarningsMicros;
  final int totalImpressions;
  final int totalClicks;
  final double ctr;
  final double rpm;

  const PublisherEarningsModel({
    required this.estimatedEarningsMicros,
    required this.finalizedEarningsMicros,
    required this.totalImpressions,
    required this.totalClicks,
    required this.ctr,
    required this.rpm,
  });

  double get estimatedRupees => estimatedEarningsMicros / 1000000.0;
  double get finalizedRupees => finalizedEarningsMicros / 1000000.0;

  factory PublisherEarningsModel.fromJson(Map<String, dynamic> json) {
    return PublisherEarningsModel(
      estimatedEarningsMicros: json['estimatedEarningsMicros'] is int
          ? json['estimatedEarningsMicros']
          : int.tryParse(json['estimatedEarningsMicros']?.toString() ?? '0') ?? 0,
      finalizedEarningsMicros: json['finalizedEarningsMicros'] is int
          ? json['finalizedEarningsMicros']
          : int.tryParse(json['finalizedEarningsMicros']?.toString() ?? '0') ?? 0,
      totalImpressions: json['totalImpressions'] is int
          ? json['totalImpressions']
          : int.tryParse(json['totalImpressions']?.toString() ?? '0') ?? 0,
      totalClicks: json['totalClicks'] is int
          ? json['totalClicks']
          : int.tryParse(json['totalClicks']?.toString() ?? '0') ?? 0,
      ctr: json['ctr'] is num ? (json['ctr'] as num).toDouble() : double.tryParse(json['ctr']?.toString() ?? '0.0') ?? 0.0,
      rpm: json['rpm'] is num ? (json['rpm'] as num).toDouble() : double.tryParse(json['rpm']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}
