import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class SupportTicketsView extends StatefulWidget {
  const SupportTicketsView({super.key});

  @override
  State<SupportTicketsView> createState() => _SupportTicketsViewState();
}

class _SupportTicketsViewState extends State<SupportTicketsView> {
  List<dynamic> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _tickets = await apiService.getSupportTickets();
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _showNewTicketDialog() {
    final subCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    String category = 'BILLING';
    String priority = 'MEDIUM';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Support / Dispute Ticket'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subject / Issue Summary', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'BILLING', child: Text('Billing & Invoicing')),
                      DropdownMenuItem(value: 'PAYOUTS', child: Text('Payouts & Withdrawals')),
                      DropdownMenuItem(value: 'INTEGRATION', child: Text('Technical & SDK Integration')),
                      DropdownMenuItem(value: 'POLICY', child: Text('Policy & Compliance Dispute')),
                      DropdownMenuItem(value: 'GENERAL', child: Text('General Assistance')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => category = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'LOW', child: Text('Low')),
                      DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                      DropdownMenuItem(value: 'HIGH', child: Text('High')),
                      DropdownMenuItem(value: 'URGENT', child: Text('Urgent')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => priority = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: msgCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Detailed Explanation', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final nav = Navigator.of(ctx);
                if (subCtrl.text.isNotEmpty && msgCtrl.text.isNotEmpty) {
                  await apiService.createSupportTicket(subCtrl.text, category, priority, msgCtrl.text);
                  nav.pop();
                  _load();
                }
              },
              child: const Text('Submit Ticket'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTicketDetails(Map<String, dynamic> ticket) async {
    final ticketId = ticket['id'];
    List<dynamic> messages = await apiService.getTicketMessages(ticketId);
    if (!mounted) return;

    final replyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDetailsState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.confirmation_number_outlined, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ticket['subject'] ?? 'Ticket',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Chip(
                label: Text(ticket['status'] ?? 'OPEN'),
                backgroundColor: ticket['status'] == 'RESOLVED' ? Colors.green.shade50 : Colors.orange.shade50,
              ),
            ],
          ),
          content: SizedBox(
            width: 540,
            height: 420,
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? const Center(child: Text('No messages in this thread.'))
                      : ListView.builder(
                          itemCount: messages.length,
                          itemBuilder: (context, idx) {
                            final m = messages[idx];
                            final isStaff = (m['senderRole'] ?? '').toString().contains('SUPER_ADMIN');
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isStaff ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: isStaff ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        isStaff ? 'Platform Support Officer' : 'User (${m['senderRole']})',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isStaff ? Colors.blue.shade800 : Colors.black87),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(m['message'] ?? '', style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: replyCtrl,
                        decoration: const InputDecoration(hintText: 'Type your message...', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (replyCtrl.text.isNotEmpty) {
                          await apiService.replySupportTicket(ticketId, replyCtrl.text);
                          replyCtrl.clear();
                          final updated = await apiService.getTicketMessages(ticketId);
                          setDetailsState(() => messages = updated);
                        }
                      },
                      child: const Text('Reply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Support Ticket'),
        onPressed: _showNewTicketDialog,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.support_agent, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No support tickets filed. Click "+ New Support Ticket" to start an inquiry.'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _tickets.length,
                  itemBuilder: (context, idx) {
                    final t = _tickets[idx];
                    final isResolved = t['status'] == 'RESOLVED' || t['status'] == 'CLOSED';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          isResolved ? Icons.check_circle : Icons.chat_bubble_outline,
                          color: isResolved ? Colors.green : Colors.blue,
                        ),
                        title: Text(t['subject'] ?? 'Ticket', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Category: ${t['category']} • Priority: ${t['priority']} • ID: ${t['id']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(t['status'] ?? 'OPEN'),
                              backgroundColor: isResolved ? Colors.green.shade50 : Colors.orange.shade50,
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                        onTap: () => _showTicketDetails(t),
                      ),
                    );
                  },
                ),
    );
  }
}
