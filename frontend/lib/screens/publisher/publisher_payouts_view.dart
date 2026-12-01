import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class PublisherPayoutsView extends StatefulWidget {
  const PublisherPayoutsView({super.key});

  @override
  State<PublisherPayoutsView> createState() => _PublisherPayoutsViewState();
}

class _PublisherPayoutsViewState extends State<PublisherPayoutsView> {
  List<dynamic> _methods = [];
  List<dynamic> _withdrawals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _methods = await apiService.getPayoutMethods();
      _withdrawals = await apiService.getWithdrawals();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Payout Accounts & Bank Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Account / UPI'),
              onPressed: () => _showAddMethodDialog(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_methods.isEmpty)
          const Text('No payout account added yet.')
        else
          ..._methods.map((m) => Card(
                child: ListTile(
                  leading: Icon(m['methodType'] == 'UPI' ? Icons.qr_code : Icons.account_balance, color: Colors.blue),
                  title: Text(m['accountHolder'] ?? m['upiId'] ?? 'Account'),
                  subtitle: Text(m['methodType'] == 'UPI' ? 'UPI: ${m['upiId']}' : 'A/C: ${m['accountNumber']} • IFSC: ${m['ifscCode']}'),
                  trailing: const Chip(label: Text('Primary')),
                ),
              )),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Withdrawal Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_outward),
              label: const Text('Request Payout'),
              onPressed: () => _showWithdrawDialog(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_withdrawals.isEmpty)
          const Text('No withdrawal requests yet.')
        else
          ..._withdrawals.map((w) => Card(
                child: ListTile(
                  leading: const Icon(Icons.payments, color: Colors.green),
                  title: Text('₹${(w['amountMicros'] / 1000000.0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Status: ${w['status']} • Ref: ${w['paymentReference'] ?? 'Pending approval'}'),
                ),
              )),
      ],
    );
  }

  void _showAddMethodDialog() {
    final holderCtrl = TextEditingController();
    final accCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();
    final upiCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Payout Account (Bank / UPI)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: holderCtrl, decoration: const InputDecoration(labelText: 'Account Holder Name')),
            TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'Bank Account Number')),
            TextField(controller: ifscCtrl, decoration: const InputDecoration(labelText: 'IFSC Code')),
            TextField(controller: upiCtrl, decoration: const InputDecoration(labelText: 'Or UPI ID (e.g. user@okhdfcbank)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final type = upiCtrl.text.isNotEmpty ? 'UPI' : 'BANK_TRANSFER';
              await apiService.addPayoutMethod(type, holderCtrl.text, accCtrl.text, ifscCtrl.text, upiCtrl.text);
              nav.pop();
              _load();
            },
            child: const Text('Save Account'),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog() {
    final amtCtrl = TextEditingController(text: '500');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request Payout'),
        content: TextField(
          controller: amtCtrl,
          decoration: const InputDecoration(labelText: 'Amount (INR) - Min ₹100'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final amt = int.tryParse(amtCtrl.text) ?? 500;
              await apiService.requestWithdrawal(amt * 1000000);
              nav.pop();
              _load();
            },
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }
}
