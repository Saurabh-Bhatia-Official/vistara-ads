/// Represents an A/B Testing experiment comparing two Campaigns.
class AbExperimentModel {
  final String id;
  final String advertiserId;
  final String name;
  final String campaignAId;
  final String campaignBId;
  final int splitPercentage;
  final String metric; // CTR, CONVERSION_RATE, CPA, ROAS
  final String status; // RUNNING, CONCLUDED
  final String? winnerCampaignId;
  final DateTime? createdAt;

  const AbExperimentModel({
    required this.id,
    required this.advertiserId,
    required this.name,
    required this.campaignAId,
    required this.campaignBId,
    required this.splitPercentage,
    required this.metric,
    required this.status,
    this.winnerCampaignId,
    this.createdAt,
  });

  bool get isRunning => status.toUpperCase() == 'RUNNING';
  bool get isConcluded => status.toUpperCase() == 'CONCLUDED';

  factory AbExperimentModel.fromJson(Map<String, dynamic> json) {
    return AbExperimentModel(
      id: json['id']?.toString() ?? '',
      advertiserId: json['advertiserId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'A/B Experiment',
      campaignAId: json['campaignAId']?.toString() ?? '',
      campaignBId: json['campaignBId']?.toString() ?? '',
      splitPercentage: json['splitPercentage'] is int
          ? json['splitPercentage']
          : int.tryParse(json['splitPercentage']?.toString() ?? '50') ?? 50,
      metric: json['metric']?.toString().toUpperCase() ?? 'CTR',
      status: json['status']?.toString().toUpperCase() ?? 'RUNNING',
      winnerCampaignId: json['winnerCampaignId']?.toString(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
