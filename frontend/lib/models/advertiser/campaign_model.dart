/// Represents an advertising campaign created by an Advertiser.
/// Manages budget limits, bidding pricing models (CPM/CPC), targeting criteria, and delivery status.
class CampaignModel {
  final String id;
  final String advertiserId;
  final String name;
  final String status; // DRAFT, PENDING_REVIEW, APPROVED, ACTIVE, PAUSED, COMPLETED, TERMINATED
  final String pricingModel; // CPM, CPC
  final int bidMicros;
  final int dailyBudgetMicros;
  final int totalBudgetMicros;
  final int spentMicros;
  final String? targetCountry;
  final String? targetDevice;
  final DateTime? startTime;
  final DateTime? endTime;
  final DateTime? createdAt;

  const CampaignModel({
    required this.id,
    required this.advertiserId,
    required this.name,
    required this.status,
    required this.pricingModel,
    required this.bidMicros,
    required this.dailyBudgetMicros,
    required this.totalBudgetMicros,
    required this.spentMicros,
    this.targetCountry,
    this.targetDevice,
    this.startTime,
    this.endTime,
    this.createdAt,
  });

  double get bidRupees => bidMicros / 1000000.0;
  double get dailyBudgetRupees => dailyBudgetMicros / 1000000.0;
  double get totalBudgetRupees => totalBudgetMicros / 1000000.0;
  double get spentRupees => spentMicros / 1000000.0;

  double get budgetProgress => totalBudgetMicros > 0 ? (spentMicros / totalBudgetMicros).clamp(0.0, 1.0) : 0.0;

  bool get isActive => status.toUpperCase() == 'ACTIVE';
  bool get isPaused => status.toUpperCase() == 'PAUSED';

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id']?.toString() ?? '',
      advertiserId: json['advertiserId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Campaign',
      status: json['status']?.toString().toUpperCase() ?? 'DRAFT',
      pricingModel: json['pricingModel']?.toString().toUpperCase() ?? 'CPM',
      bidMicros: json['bidMicros'] is int ? json['bidMicros'] : int.tryParse(json['bidMicros']?.toString() ?? '0') ?? 0,
      dailyBudgetMicros: json['dailyBudgetMicros'] is int
          ? json['dailyBudgetMicros']
          : int.tryParse(json['dailyBudgetMicros']?.toString() ?? '0') ?? 0,
      totalBudgetMicros: json['totalBudgetMicros'] is int
          ? json['totalBudgetMicros']
          : int.tryParse(json['totalBudgetMicros']?.toString() ?? '0') ?? 0,
      spentMicros: json['spentMicros'] is int
          ? json['spentMicros']
          : int.tryParse(json['spentMicros']?.toString() ?? '0') ?? 0,
      targetCountry: json['targetCountry']?.toString(),
      targetDevice: json['targetDevice']?.toString(),
      startTime: json['startTime'] != null ? DateTime.tryParse(json['startTime'].toString()) : null,
      endTime: json['endTime'] != null ? DateTime.tryParse(json['endTime'].toString()) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'advertiserId': advertiserId,
      'name': name,
      'status': status,
      'pricingModel': pricingModel,
      'bidMicros': bidMicros,
      'dailyBudgetMicros': dailyBudgetMicros,
      'totalBudgetMicros': totalBudgetMicros,
      'spentMicros': spentMicros,
      'targetCountry': targetCountry,
      'targetDevice': targetDevice,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
