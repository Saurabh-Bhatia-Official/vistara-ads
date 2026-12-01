import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminOverviewView extends StatefulWidget {
  const AdminOverviewView({super.key});

  @override
  State<AdminOverviewView> createState() => _AdminOverviewViewState();
}

class _AdminOverviewViewState extends State<AdminOverviewView> {
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _stats = await apiService.getAdminOverview();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final rev = (_stats['platformRevenueMicros'] ?? 0) / 1000000.0;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Marketplace Super Admin Console', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _card('Platform Revenue (Commission)', '₹${rev.toStringAsFixed(2)}', Colors.green),
            _card('Active Publishers', '${_stats['publishersCount'] ?? 0}', Colors.blue),
            _card('Active Advertisers', '${_stats['advertisersCount'] ?? 0}', Colors.indigo),
            _card('Active Campaigns', '${_stats['activeCampaignsCount'] ?? 0}', Colors.teal),
            _card('Total Impressions', '${_stats['totalImpressions'] ?? 0}', Colors.purple),
            _card('Pending Payouts', '${_stats['pendingPayoutsCount'] ?? 0}', Colors.orange),
            _card('Open Fraud Alerts', '${_stats['openFraudAlertsCount'] ?? 0}', Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _card(String title, String val, Color color) {
    return SizedBox(
      width: 250,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Text(val, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
