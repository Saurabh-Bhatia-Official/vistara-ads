import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminFraudView extends StatefulWidget {
  const AdminFraudView({super.key});

  @override
  State<AdminFraudView> createState() => _AdminFraudViewState();
}

class _AdminFraudViewState extends State<AdminFraudView> {
  List<dynamic> _alerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _alerts = await apiService.getFraudAlerts();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(child: Text('No fraud alerts. Marketplace traffic healthy.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _alerts.length,
                  itemBuilder: (context, idx) {
                    final a = _alerts[idx];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.warning, color: Colors.orange),
                        title: Text(a['description']),
                        subtitle: Text('Severity: ${a['severity']} • Entity: ${a['entityType']} (${a['entityId']})'),
                        trailing: OutlinedButton(
                          onPressed: () async {
                            await apiService.resolveFraudAlert(a['id']);
                            _load();
                          },
                          child: const Text('Resolve'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
