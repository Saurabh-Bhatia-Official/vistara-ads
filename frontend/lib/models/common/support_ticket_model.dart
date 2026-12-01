/// Represents a customer support or dispute ticket in the Vistara platform.
class SupportTicketModel {
  final String id;
  final String userId;
  final String subject;
  final String category;
  final String priority;
  final String status; // OPEN, IN_PROGRESS, RESOLVED, CLOSED
  final DateTime? createdAt;

  const SupportTicketModel({
    required this.id,
    required this.userId,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    this.createdAt,
  });

  bool get isOpen => status.toUpperCase() == 'OPEN' || status.toUpperCase() == 'IN_PROGRESS';

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      subject: json['subject']?.toString() ?? 'Support Request',
      category: json['category']?.toString() ?? 'GENERAL',
      priority: json['priority']?.toString().toUpperCase() ?? 'MEDIUM',
      status: json['status']?.toString().toUpperCase() ?? 'OPEN',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
