import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../models/models.dart';
import '../../widgets/advertiser/creative_preview_dialog.dart';
import '../../widgets/advertiser/upload_creative_poster_dialog.dart';

class AdvertiserCampaignsView extends StatefulWidget {
  const AdvertiserCampaignsView({super.key});

  @override
  State<AdvertiserCampaignsView> createState() => _AdvertiserCampaignsViewState();
}

class _AdvertiserCampaignsViewState extends State<AdvertiserCampaignsView> {
  List<CampaignModel> _campaigns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rawList = await apiService.getCampaigns();
      _campaigns = rawList.map((c) => CampaignModel.fromJson(c)).toList();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _campaigns.where((c) => c.isActive).length;
    final totalBudget = _campaigns.fold<double>(0.0, (acc, c) => acc + c.totalBudgetRupees);
    final totalSpent = _campaigns.fold<double>(0.0, (acc, c) => acc + c.spentRupees);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Create Campaign'),
        onPressed: () => _showAddCampaignDialog(),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Explanatory Header Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF065F46), Color(0xFF059669)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ad Campaigns & Bidding Strategy',
                                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'A Campaign defines your business goal, target audience (Geo & Device), budget constraints, and bidding rate.',
                                  style: TextStyle(color: Color(0xFFA7F3D0), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'How It Works: In First-Price CPM auctions, your bid competes in real time when a publisher impression occurs. Attach banner or native creatives to your campaigns to start serving impressions across verified publisher properties.',
                        style: TextStyle(color: Color(0xFFECFDF5), fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildStatChip('Total Campaigns', '${_campaigns.length}', Icons.layers),
                          _buildStatChip('Active Campaigns', '$activeCount', Icons.check_circle_outline),
                          _buildStatChip('Total Allocated Budget', '₹${totalBudget.toStringAsFixed(2)}', Icons.account_balance_wallet),
                          _buildStatChip('Cumulative Spend', '₹${totalSpent.toStringAsFixed(2)}', Icons.trending_up),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Campaigns (${_campaigns.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Create New Campaign'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showAddCampaignDialog(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_campaigns.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.campaign_outlined, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No advertising campaigns created yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                            'Launch your first campaign with a daily budget and CPM bid to begin reaching audiences on verified publisher websites and mobile apps.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Launch Your First Campaign'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
                            onPressed: () => _showAddCampaignDialog(),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._campaigns.map((c) => _buildCampaignCard(c)),
              ],
            ),
    );
  }

  Widget _buildStatChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 11),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignCard(CampaignModel c) {
    final isActive = c.isActive;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.campaign,
                    color: isActive ? const Color(0xFF059669) : const Color(0xFF64748B),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Target: ${c.targetCountry ?? 'Global'} • ${c.targetDevice ?? 'All Devices'}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ID: ${c.id}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isActive ? const Color(0xFF86EFAC) : const Color(0xFFCBD5E1)),
                  ),
                  child: Text(
                    c.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isActive ? const Color(0xFF15803D) : const Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  tooltip: isActive ? 'Pause Campaign' : 'Resume Campaign',
                  icon: Icon(
                    isActive ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    color: isActive ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                    size: 28,
                  ),
                  onPressed: () async {
                    await apiService.toggleCampaign(c.id, !isActive);
                    _load();
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Metrics Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricCol('Pricing Model', '${c.pricingModel} Auction'),
                _buildMetricCol('Max Bid', '₹${c.bidRupees.toStringAsFixed(2)} CPM'),
                _buildMetricCol('Daily Budget', '₹${c.dailyBudgetRupees.toStringAsFixed(2)}'),
                _buildMetricCol('Total Budget', '₹${c.totalBudgetRupees.toStringAsFixed(2)}'),
                _buildMetricCol('Total Spent', '₹${c.spentRupees.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 12),

            // Budget Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Budget Consumption Pacing', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                    Text(
                      '${(c.budgetProgress * 100).toStringAsFixed(1)}% Used',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: c.budgetProgress,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      c.budgetProgress > 0.9 ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: const Text('View Creatives'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    side: const BorderSide(color: Color(0xFFA7F3D0)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onPressed: () => _showCampaignCreativesModal(c),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_photo_alternate, size: 16),
                  label: const Text('Upload Poster'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: () => showUploadCreativePosterDialog(
                    context,
                    campaignId: c.id,
                    campaignName: c.name,
                    onCreated: _load,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCampaignCreativesModal(CampaignModel c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.photo_library, color: Color(0xFF059669)),
            const SizedBox(width: 8),
            Expanded(child: Text('Creatives & Posters: ${c.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
        content: SizedBox(
          width: 720,
          height: 480,
          child: FutureBuilder<List<dynamic>>(
            future: apiService.getCreatives(c.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snapshot.data ?? [];
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined, size: 54, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('No creative posters uploaded for this campaign yet.'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.cloud_upload_rounded),
                        label: const Text('Upload Poster Now'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
                        onPressed: () {
                          Navigator.pop(ctx);
                          showUploadCreativePosterDialog(context, campaignId: c.id, campaignName: c.name, onCreated: _load);
                        },
                      ),
                    ],
                  ),
                );
              }
              return ListView.separated(
                itemCount: list.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final crt = list[i] as Map<String, dynamic>;
                  final imgUrl = crt['imageUrl'] as String?;
                  final hasImage = imgUrl != null && imgUrl.isNotEmpty;
                  return ListTile(
                    leading: hasImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              imgUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => const Icon(Icons.image, size: 40),
                            ),
                          )
                        : const Icon(Icons.ad_units, size: 40, color: Color(0xFF2563EB)),
                    title: Text(crt['title'] ?? crt['name'] ?? 'Poster', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${crt['format'] ?? "BANNER"} • ${crt['width']}x${crt['height']} px • Status: ${crt['status'] ?? "ACTIVE"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.visibility, size: 14),
                          label: const Text('Preview'),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => CreativePreviewDialog(creative: crt),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton.icon(
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('Upload Another Poster'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              showUploadCreativePosterDialog(context, campaignId: c.id, campaignName: c.name, onCreated: _load);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCol(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
      ],
    );
  }

  void _showAddCampaignDialog() {
    final nameCtrl = TextEditingController(text: 'Brand Awareness Q4');
    final bidCtrl = TextEditingController(text: '25.0');
    final dailyCtrl = TextEditingController(text: '500.0');
    final budgetCtrl = TextEditingController(text: '2000.0');
    String pricingModel = 'CPM';
    String targetCountry = 'ALL';
    String targetDevice = 'ALL';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.campaign, color: Color(0xFF059669)),
              SizedBox(width: 8),
              Text('Create New Ad Campaign', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configure campaign pricing, pacing, and audience targeting for real-time publisher auction matching.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Campaign Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: pricingModel,
                    decoration: const InputDecoration(labelText: 'Pricing Model', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'CPM', child: Text('CPM (Cost Per 1,000 Impressions Auction)')),
                      DropdownMenuItem(value: 'CPC', child: Text('CPC (Cost Per Verified Ad Click)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => pricingModel = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: bidCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Max Bid Price (INR)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: dailyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Daily Budget Cap (INR)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: budgetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Total Lifetime Budget (INR)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: targetCountry,
                          decoration: const InputDecoration(labelText: 'Target Geography', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: 'ALL', child: Text('All Countries (Global)')),
                            DropdownMenuItem(value: 'IN', child: Text('India (IN)')),
                            DropdownMenuItem(value: 'US', child: Text('United States (US)')),
                            DropdownMenuItem(value: 'GB', child: Text('United Kingdom (GB)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setDialogState(() => targetCountry = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: targetDevice,
                          decoration: const InputDecoration(labelText: 'Target Device', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: 'ALL', child: Text('All Devices')),
                            DropdownMenuItem(value: 'DESKTOP', child: Text('Desktop Web')),
                            DropdownMenuItem(value: 'MOBILE', child: Text('Mobile Web & Apps')),
                            DropdownMenuItem(value: 'TABLET', child: Text('Tablets')),
                          ],
                          onChanged: (val) {
                            if (val != null) setDialogState(() => targetDevice = val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white),
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final bidMicros = ((double.tryParse(bidCtrl.text) ?? 25.0) * 1000000).toInt();
                final dailyMicros = ((double.tryParse(dailyCtrl.text) ?? 500.0) * 1000000).toInt();
                final budgetMicros = ((double.tryParse(budgetCtrl.text) ?? 2000.0) * 1000000).toInt();
                await apiService.createCampaign(nameCtrl.text, pricingModel, bidMicros, dailyMicros, budgetMicros);
                nav.pop();
                _load();
              },
              child: const Text('Launch Campaign'),
            ),
          ],
        ),
      ),
    );
  }
}
