import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';

class PublisherEarningsView extends StatefulWidget {
  const PublisherEarningsView({super.key});

  @override
  State<PublisherEarningsView> createState() => _PublisherEarningsViewState();
}

class _PublisherEarningsViewState extends State<PublisherEarningsView> {
  Map<String, dynamic> _data = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _data = await apiService.getPublisherEarnings();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final est = (_data['estimatedEarningsMicros'] ?? 0) / 1000000.0;
    final fin = (_data['finalizedEarningsMicros'] ?? 0) / 1000000.0;
    final imps = _data['totalImpressions'] ?? 0;
    final clks = _data['totalClicks'] ?? 0;
    final ctr = (_data['ctr'] ?? 0.0) as double;
    final rpm = (_data['rpm'] ?? 0.0) as double;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Earnings Dashboard', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _metricCard('Estimated Earnings', '₹${est.toStringAsFixed(2)}', 'Real-time unfinalized revenue', Colors.blue),
              _metricCard('Finalized Balance', '₹${fin.toStringAsFixed(2)}', 'Available for withdrawal', Colors.green),
              _metricCard('Total Impressions', NumberFormat.compact().format(imps), 'Rendered ad views', Colors.purple),
              _metricCard('Total Clicks', NumberFormat.compact().format(clks), 'Verified ad clicks', Colors.orange),
              _metricCard('Avg CTR', '${ctr.toStringAsFixed(2)}%', 'Click-through rate', Colors.teal),
              _metricCard('Page RPM', '₹${rpm.toStringAsFixed(2)}', 'Revenue per 1,000 views', Colors.indigo),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String val, String subtitle, Color color) {
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Text(val, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
