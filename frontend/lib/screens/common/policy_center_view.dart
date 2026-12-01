import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class PolicyCenterView extends StatefulWidget {
  final bool isPublisher;
  const PolicyCenterView({super.key, required this.isPublisher});

  @override
  State<PolicyCenterView> createState() => _PolicyCenterViewState();
}

class _PolicyCenterViewState extends State<PolicyCenterView> {
  List<dynamic> _violations = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      if (widget.isPublisher) {
        _violations = await apiService.getPublisherViolations();
      } else {
        _violations = await apiService.getAdvertiserViolations();
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Policy Center & Compliance', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFFF8FAFC),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Platform Content Policy Baseline:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('• No malicious software, phishing or deceptive landing pages.'),
                Text('• No invalid traffic generation, click farms or auto-refresh iframes.'),
                Text('• Adhering to DPDP Act 2023 & industry viewability standards.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Policy Violations & Account Warnings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_violations.isEmpty)
          const Text('Your account is in good standing. 0 policy violations.')
        else
          ..._violations.map((v) => Card(
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: Text(v['policyName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Reason: ${v['reason']} • Severity: ${v['severity']}'),
                  trailing: ElevatedButton(
                    onPressed: () => _showAppealDialog(v['id']),
                    child: const Text('Appeal'),
                  ),
                ),
              )),
      ],
    );
  }

  void _showAppealDialog(String violationId) {
    final expCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Policy Appeal'),
        content: TextField(
          controller: expCtrl,
          decoration: const InputDecoration(labelText: 'Explain steps taken to rectify the violation'),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              if (widget.isPublisher) {
                await apiService.submitPublisherAppeal(violationId, expCtrl.text);
              } else {
                await apiService.submitAdvertiserAppeal(violationId, expCtrl.text);
              }
              nav.pop();
              _load();
            },
            child: const Text('Submit Appeal'),
          ),
        ],
      ),
    );
  }
}
