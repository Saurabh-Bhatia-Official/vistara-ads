import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminSystemSettingsView extends StatefulWidget {
  const AdminSystemSettingsView({super.key});

  @override
  State<AdminSystemSettingsView> createState() => _AdminSystemSettingsViewState();
}

class _AdminSystemSettingsViewState extends State<AdminSystemSettingsView> {
  Map<String, dynamic> _config = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _config = await apiService.getPlatformConfig();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('System Settings & Platform Configuration', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Manage platform branding, revenue-sharing, minimum payout thresholds, and ad quality rules.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Platform & Branding', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(height: 24),
                  ListTile(
                    leading: const Icon(Icons.hub, color: Color(0xFF2563EB)),
                    title: const Text('Platform Name'),
                    subtitle: Text('${_config['platformName'] ?? 'Vistara Ads'}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.business, color: Colors.indigo),
                    title: const Text('Legal Entity / Company'),
                    subtitle: Text('${_config['companyName'] ?? 'Vistara Media Systems'}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.currency_exchange, color: Colors.green),
                    title: const Text('Primary Currency'),
                    subtitle: Text('${_config['primaryCurrency'] ?? 'INR'} (Indian Rupee)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Revenue Sharing & Finance Rules', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.edit, size: 14),
                        label: const Text('Set Commission Cut'),
                        onPressed: () => _showEditCommissionDialog(),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  ListTile(
                    leading: const Icon(Icons.pie_chart, color: Colors.teal),
                    title: const Text('Company Commission & Publisher Cut'),
                    subtitle: Text('Company Commission: ${_config['defaultPlatformRevSharePercent'] ?? 30.0}% • Publisher Gets: ${_config['defaultPublisherRevSharePercent'] ?? 70.0}%'),
                    trailing: const Chip(label: Text('Active Rule', style: TextStyle(fontSize: 10, color: Colors.teal))),
                  ),
                  ListTile(
                    leading: const Icon(Icons.payments, color: Colors.deepOrange),
                    title: const Text('Minimum Withdrawal Threshold'),
                    subtitle: Text('₹${((_config['minimumWithdrawalThresholdMicros'] ?? 100000000) / 1000000.0).toStringAsFixed(2)}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.public, color: Colors.blue),
                    title: const Text('Supported Operating Countries'),
                    subtitle: Text('${_config['supportedCountries'] ?? 'IN, US, GB, AE, SG, CA, AU, DE'}'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ad Quality & Brand Safety Controls', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(height: 24),
                  SwitchListTile(
                    value: _config['adQualityReviewEnabled'] ?? true,
                    title: const Text('Mandatory Ad Quality Review'),
                    subtitle: const Text('Requires Super Admin approval before new advertiser creatives can be served.'),
                    onChanged: (val) async {
                      setState(() => _config['adQualityReviewEnabled'] = val);
                      await apiService.updatePlatformConfig({'adQualityReviewEnabled': val});
                    },
                  ),
                  SwitchListTile(
                    value: _config['brandSafetyFilterEnabled'] ?? true,
                    title: const Text('Automated Brand Safety Filtering'),
                    subtitle: const Text('Automatically enforces category blacklists and blocks adult/gambling content.'),
                    onChanged: (val) async {
                      setState(() => _config['brandSafetyFilterEnabled'] = val);
                      await apiService.updatePlatformConfig({'brandSafetyFilterEnabled': val});
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditCommissionDialog() {
    double companyComm = (_config['defaultPlatformRevSharePercent'] as num?)?.toDouble() ?? 30.0;
    double pubShare = (_config['defaultPublisherRevSharePercent'] as num?)?.toDouble() ?? 70.0;
    final commCtrl = TextEditingController(text: companyComm.toStringAsFixed(1));
    final pubCtrl = TextEditingController(text: pubShare.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Set Company Commission & Publisher Cut'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Configure the platform commission percentage deducted from advertising spend before crediting the publisher.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Company Platform Commission (%)',
                  suffixText: '%',
                  helperText: 'Deducted as platform revenue on every ad event',
                ),
                onChanged: (val) {
                  final c = double.tryParse(val);
                  if (c != null && c >= 0 && c <= 100) {
                    setDialogState(() {
                      pubCtrl.text = (100.0 - c).toStringAsFixed(1);
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pubCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Publisher Revenue Share (%)',
                  suffixText: '%',
                  helperText: 'Amount the publisher gets after company cut',
                ),
                onChanged: (val) {
                  final p = double.tryParse(val);
                  if (p != null && p >= 0 && p <= 100) {
                    setDialogState(() {
                      commCtrl.text = (100.0 - p).toStringAsFixed(1);
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final c = double.tryParse(commCtrl.text) ?? 30.0;
                final p = double.tryParse(pubCtrl.text) ?? 70.0;
                await apiService.updatePlatformConfig({
                  'defaultPlatformRevSharePercent': c,
                  'defaultPublisherRevSharePercent': p,
                });
                nav.pop();
                _load();
              },
              child: const Text('Save Commission Policy'),
            ),
          ],
        ),
      ),
    );
  }
}
