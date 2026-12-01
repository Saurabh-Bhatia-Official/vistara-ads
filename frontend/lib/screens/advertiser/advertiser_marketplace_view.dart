import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdvertiserMarketplaceView extends StatefulWidget {
  const AdvertiserMarketplaceView({super.key});

  @override
  State<AdvertiserMarketplaceView> createState() => _AdvertiserMarketplaceViewState();
}

class _AdvertiserMarketplaceViewState extends State<AdvertiserMarketplaceView> {
  List<dynamic> _inventory = [];
  List<dynamic> _deals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _inventory = await apiService.getMarketplaceInventory();
      _deals = await apiService.getDirectDeals();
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Publisher Inventory Marketplace', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Discover verified publisher ad slots across websites & apps, or negotiate direct deals.', style: TextStyle(color: Colors.grey)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Inventory',
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Available Publisher Ad Inventory', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_inventory.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No publisher placements currently listed in the marketplace.')),
              ),
            )
          else
            ..._inventory.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.ad_units, color: Color(0xFF2563EB)),
                    ),
                    title: Text('${item['name']} (${item['width']}x${item['height']})'),
                    subtitle: Text('Domain/App: ${item['domainOrApp'] ?? "Verified Publisher"} • Floor CPM: ₹${((item['floorCpmMicros'] ?? 0) / 1000000.0).toStringAsFixed(2)} • Type: ${item['format']}'),
                    trailing: ElevatedButton.icon(
                      icon: const Icon(Icons.handshake_outlined, size: 16),
                      label: const Text('Direct Deal'),
                      onPressed: () => _showCreateDealDialog(item),
                    ),
                  ),
                )),
          const SizedBox(height: 24),
          const Text('Active Direct Deals', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_deals.isEmpty)
            const Text('No direct deals established yet.')
          else
            ..._deals.map((d) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.verified, color: Colors.green),
                    title: Text(d['dealName']),
                    subtitle: Text('Fixed CPM: ₹${((d['fixedCpmMicros'] ?? 0) / 1000000.0).toStringAsFixed(2)} • Status: ${d['status']}'),
                    trailing: const Chip(label: Text('ACTIVE', style: TextStyle(fontSize: 11, color: Colors.green))),
                  ),
                )),
        ],
      ),
    );
  }

  void _showCreateDealDialog(Map<String, dynamic> item) {
    final dealNameCtrl = TextEditingController(text: 'Direct Deal - ${item['name']}');
    final cpmCtrl = TextEditingController(text: ((item['floorCpmMicros'] ?? 10000000) / 1000000.0).toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Negotiate Direct Deal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: dealNameCtrl, decoration: const InputDecoration(labelText: 'Deal Agreement Name')),
            const SizedBox(height: 12),
            TextField(
              controller: cpmCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Fixed Negotiated CPM (₹)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final cpm = (double.tryParse(cpmCtrl.text) ?? 10.0) * 1000000.0;
              final pubId = item['publisherId'] ?? item['propertyId'] ?? 'pub_demo_001';
              await apiService.createDirectDeal(
                apiService.advertiserId ?? apiService.userId ?? 'adv_demo_001',
                pubId,
                item['placementId'],
                dealNameCtrl.text,
                cpm.toInt(),
              );
              nav.pop();
              _load();
            },
            child: const Text('Establish Deal'),
          ),
        ],
      ),
    );
  }
}
