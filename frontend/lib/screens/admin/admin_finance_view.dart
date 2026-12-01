import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminFinanceView extends StatefulWidget {
  const AdminFinanceView({super.key});

  @override
  State<AdminFinanceView> createState() => _AdminFinanceViewState();
}

class _AdminFinanceViewState extends State<AdminFinanceView> {
  Map<String, dynamic> _rec = {};
  List<dynamic> _payouts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _rec = await apiService.getLedgerReconciliation();
      _payouts = await apiService.getAdminPayouts();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final isBalanced = _rec['isBalanced'] ?? true;
    final debits = (_rec['totalDebitsMicros'] ?? 0) / 1000000.0;
    final credits = (_rec['totalCreditsMicros'] ?? 0) / 1000000.0;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Double-Entry Ledger Integrity & Reconciliation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          color: isBalanced ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(isBalanced ? Icons.check_circle : Icons.error, color: isBalanced ? Colors.green : Colors.red, size: 36),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBalanced ? 'Ledger is 100% Balanced' : 'Ledger Inconsistency Detected',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isBalanced ? Colors.green.shade800 : Colors.red.shade800),
                    ),
                    Text('Total Debits: ₹${debits.toStringAsFixed(2)} | Total Credits: ₹${credits.toStringAsFixed(2)} | Variance: ₹${_rec['varianceMicros'] ?? 0}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Non-Automatic Billability & Earnings Reconciliation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      SizedBox(height: 4),
                      Text('Enforces IVT fraud filtering, verifies zero ledger drift, and unlocks verified earnings into withdrawable publisher balance.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.verified_user),
                  label: const Text('Reconcile & Finalize'),
                  onPressed: () async {
                    final res = await apiService.finalizeEarnings();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(res['status'] ?? 'Earnings reconciled and finalized')),
                      );
                    }
                    _load();
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Payout Approval Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ..._payouts.map((p) {
          final isPaid = p['status'] == 'PAID';
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.payments),
              title: Text('₹${(p['amountMicros'] / 1000000.0).toStringAsFixed(2)} • Pub: ${p['publisherId']}'),
              subtitle: Text('Status: ${p['status']} • Ref: ${p['paymentReference'] ?? 'None'}'),
              trailing: !isPaid
                  ? ElevatedButton(
                      onPressed: () async {
                        await apiService.markPayoutPaid(p['id'], 'UTR${DateTime.now().millisecondsSinceEpoch}');
                        _load();
                      },
                      child: const Text('Mark Paid'),
                    )
                  : const Chip(label: Text('Paid')),
            ),
          );
        }),
      ],
    );
  }
}
