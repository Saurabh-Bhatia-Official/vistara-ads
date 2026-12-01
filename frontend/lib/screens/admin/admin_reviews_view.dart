import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminReviewsView extends StatefulWidget {
  const AdminReviewsView({super.key});

  @override
  State<AdminReviewsView> createState() => _AdminReviewsViewState();
}

class _AdminReviewsViewState extends State<AdminReviewsView> {
  List<dynamic> _properties = [];
  List<dynamic> _campaigns = [];
  List<dynamic> _creatives = [];
  List<dynamic> _appeals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _properties = await apiService.getAdminProperties();
      _campaigns = await apiService.getAdminCampaigns();
      _creatives = await apiService.getCreativesReviewQueue();
      _appeals = await apiService.getAdminAppeals();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Pending Property Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ..._properties.map((p) => Card(
              child: ListTile(
                title: Text(p['name']),
                subtitle: Text('${p['domainOrBundle']} • Status: ${p['verificationStatus']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: () async {
                        await apiService.decideProperty(p['id'], true);
                        _load();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () async {
                        await apiService.decideProperty(p['id'], false);
                        _load();
                      },
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 24),
        const Text('Pending Campaign Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_campaigns.isEmpty)
          const Text('No campaigns pending review.')
        else
          ..._campaigns.map((c) => Card(
                child: ListTile(
                  leading: const Icon(Icons.campaign, color: Colors.blue),
                  title: Text(c['name']),
                  subtitle: Text('${c['pricingModel']} • Budget: ₹${(c['totalBudgetMicros'] / 1000000.0).toStringAsFixed(2)} • Status: ${c['status']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () async {
                          await apiService.decideCampaign(c['id'], true);
                          _load();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () async {
                          await apiService.decideCampaign(c['id'], false);
                          _load();
                        },
                      ),
                    ],
                  ),
                ),
              )),
        const SizedBox(height: 24),
        const Text('Ad Quality & Brand Safety: Creative Review Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_creatives.isEmpty)
          const Text('No creative posters pending review.')
        else
          ..._creatives.map((c) => Card(
                child: ListTile(
                  leading: c['imageUrl'] != null && c['imageUrl'].toString().isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            c['imageUrl'],
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.image),
                          ),
                        )
                      : const Icon(Icons.brush),
                  title: Text('${c['name']} (${c['width']}x${c['height']})'),
                  subtitle: Text('Status: ${c['status']} • Title: ${c['title'] ?? ""} • URL: ${c['landingUrl'] ?? ""}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                        tooltip: 'Approve Creative',
                        onPressed: () async {
                          await apiService.decideCreative(c['id'], true);
                          _load();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                        tooltip: 'Reject (Policy Violation)',
                        onPressed: () async {
                          await apiService.decideCreative(c['id'], false, rejectionReason: 'Brand Safety / Policy Violation');
                          _load();
                        },
                      ),
                    ],
                  ),
                ),
              )),
        const SizedBox(height: 24),
        const Text('Pending Policy Appeals Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_appeals.isEmpty)
          const Text('No appeals pending review.')
        else
          ..._appeals.map((a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.gavel),
                  title: Text('Explanation: ${a['explanation']}'),
                  subtitle: Text('Status: ${a['status']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          await apiService.decideAppeal(a['id'], true);
                          _load();
                        },
                        child: const Text('Approve'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () async {
                          await apiService.decideAppeal(a['id'], false);
                          _load();
                        },
                        child: const Text('Reject'),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
