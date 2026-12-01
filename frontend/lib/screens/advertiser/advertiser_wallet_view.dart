import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdvertiserWalletView extends StatefulWidget {
  const AdvertiserWalletView({super.key});

  @override
  State<AdvertiserWalletView> createState() => _AdvertiserWalletViewState();
}

class _AdvertiserWalletViewState extends State<AdvertiserWalletView> {
  Map<String, dynamic> _profile = {};
  List<dynamic> _invoices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _profile = await apiService.getAdvertiserProfile();
      _invoices = await apiService.getInvoices();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final balance = (_profile['balanceMicros'] ?? 0) / 1000000.0;
    final reserved = (_profile['reservedMicros'] ?? 0) / 1000000.0;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Wallet & Billing', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Available Balance', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Text('₹${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 8),
                Text('Reserved for active auction pacing: ₹${reserved.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_card),
                  label: const Text('Top Up Account Balance'),
                  onPressed: () => _showTopUpDialog(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('GST Tax Invoices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_invoices.isEmpty)
          const Text('No invoices generated for current period.')
        else
          ..._invoices.map((inv) => Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text(inv['invoiceNumber']),
                  subtitle: Text('Amount: ₹${(inv['totalMicros'] / 1000000.0).toStringAsFixed(2)} • Period: ${inv['period']}'),
                  trailing: const Chip(label: Text('Paid')),
                ),
              )),
      ],
    );
  }

  void _showTopUpDialog() {
    final amtCtrl = TextEditingController(text: '2000');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Top Up Advertiser Balance'),
        content: TextField(
          controller: amtCtrl,
          decoration: const InputDecoration(labelText: 'Amount in INR'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final amt = int.tryParse(amtCtrl.text) ?? 2000;
              await apiService.topUpAdvertiser(amt * 1000000, 'MANUAL_BANK_TRANSFER', 'REF_${DateTime.now().millisecondsSinceEpoch}');
              nav.pop();
              _load();
            },
            child: const Text('Confirm Top-Up'),
          ),
        ],
      ),
    );
  }
}
