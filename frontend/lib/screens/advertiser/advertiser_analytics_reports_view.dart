import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';
import '../../widgets/advertiser/upload_creative_poster_dialog.dart';

typedef AdvertiserConversionsView = AdvertiserAnalyticsReportsView;

class AdvertiserAnalyticsReportsView extends StatefulWidget {
  const AdvertiserAnalyticsReportsView({super.key});

  @override
  State<AdvertiserAnalyticsReportsView> createState() => _AdvertiserAnalyticsReportsViewState();
}

class _AdvertiserAnalyticsReportsViewState extends State<AdvertiserAnalyticsReportsView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedRange = 'Last 7 Days';
  final List<String> _ranges = ['Today', 'Last 7 Days', 'Last 30 Days', 'This Month', 'All Time'];
  Map<String, dynamic> _analytics = {};
  List<dynamic> _conversionActions = [];
  List<dynamic> _campaigns = [];
  final Map<String, String> _goalCampaignSelections = {};
  final Map<String, int> _goalFormatTab = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        apiService.getAdvertiserAnalytics(_selectedRange),
        apiService.getConversions(),
        apiService.getCampaigns(),
      ]);
      _analytics = results[0] as Map<String, dynamic>;
      _conversionActions = results[1] as List<dynamic>;
      _campaigns = results[2] as List<dynamic>;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _exportCsv() async {
    try {
      final csv = await apiService.exportAdvertiserReportCsv(_selectedRange);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.file_download_outlined, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Text('Performance Report CSV ($_selectedRange)'),
            ],
          ),
          content: SizedBox(
            width: 650,
            height: 380,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CSV performance report generated successfully from live campaign metrics.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        csv,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Color(0xFF38BDF8),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Copy CSV Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: csv));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Campaign report CSV copied to clipboard!'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export CSV: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showAddConversionDialog() {
    final nameCtrl = TextEditingController(text: 'E-commerce Purchase');
    String cat = 'PURCHASE';
    String? selectedCampaignId = _campaigns.isNotEmpty ? _campaigns.first['id'] as String : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final effectiveCampId = selectedCampaignId ?? '{CAMPAIGN_ID}';
          final origin = ApiService.backendOrigin;
          final previewSnippet = '<iframe src="$origin/t/conv?campaignId=$effectiveCampId&action=$cat" width="1" height="1" frameborder="0" scrolling="no" style="display:none;border:none;width:1px;height:1px;"></iframe>';

          return AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.track_changes_rounded, color: Color(0xFF2563EB)),
                SizedBox(width: 8),
                Text('Create Conversion Action'),
              ],
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Action Name',
                        hintText: 'e.g. Order Placed / Checkout Success',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: cat,
                      decoration: const InputDecoration(
                        labelText: 'Conversion Event Category',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'PURCHASE', child: Text('Purchase / Transaction')),
                        DropdownMenuItem(value: 'SIGNUP', child: Text('Sign Up / Registration')),
                        DropdownMenuItem(value: 'LEAD', child: Text('Qualified Lead / Contact Form')),
                        DropdownMenuItem(value: 'PAGE_VIEW', child: Text('Key Page View / Landing')),
                        DropdownMenuItem(value: 'ADD_TO_CART', child: Text('Add To Cart')),
                        DropdownMenuItem(value: 'OTHER', child: Text('Custom Event')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDlgState(() => cat = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String?>(
                      initialValue: selectedCampaignId,
                      decoration: const InputDecoration(
                        labelText: 'Link Campaign (Auto-Fill Campaign ID)',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('{CAMPAIGN_ID} (Dynamic placeholder)'),
                        ),
                        ..._campaigns.map((c) => DropdownMenuItem<String?>(
                          value: c['id'] as String,
                          child: Text('${c['name']} (${c['id']})'),
                        )),
                      ],
                      onChanged: (val) {
                        setDlgState(() => selectedCampaignId = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Generated 1x1 Iframe Tracking Embed:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        previewSnippet,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF38BDF8)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.copy, size: 14),
                          label: const Text('Copy Iframe Snippet'),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: previewSnippet));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Conversion tracking iframe snippet copied!'), backgroundColor: Color(0xFF10B981)),
                            );
                          },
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final nav = Navigator.of(ctx);
                  await apiService.createConversionAction(
                    nameCtrl.text.trim().isEmpty ? 'Conversion Action' : nameCtrl.text.trim(),
                    cat,
                    campaignId: selectedCampaignId,
                  );
                  nav.pop();
                  _load();
                },
                child: const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.15))),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.analytics_rounded, color: Color(0xFF2563EB), size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Advertiser Analytics & Reports',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track real-time ad performance, impression delivery, click-through rates, and export financial summaries.',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Date range dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRange,
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          items: _ranges.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                          onChanged: (val) {
                            if (val != null && val != _selectedRange) {
                              setState(() => _selectedRange = val);
                              _load();
                            }
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded),
                      tooltip: 'Refresh Analytics',
                      onPressed: _load,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.file_download_outlined, size: 18),
                      label: const Text('Export CSV Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onPressed: _exportCsv,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Tab bar
          Container(
            color: Theme.of(context).cardColor,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(icon: Icon(Icons.speed_rounded, size: 18), text: 'Performance KPIs'),
                Tab(icon: Icon(Icons.campaign_rounded, size: 18), text: 'Campaign Breakdown'),
                Tab(icon: Icon(Icons.image_outlined, size: 18), text: 'Creative Posters'),
                Tab(icon: Icon(Icons.track_changes_rounded, size: 18), text: 'Conversion Goals'),
                Tab(icon: Icon(Icons.show_chart_rounded, size: 18), text: 'Daily Trends'),
              ],
            ),
          ),
          // Content
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildCampaignsTab(),
                      _buildCreativesTab(),
                      _buildConversionsTab(),
                      _buildDailyTrendsTab(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    final num totalSpendMicros = _analytics['totalSpendMicros'] ?? 0;
    final double spendRupees = totalSpendMicros / 1000000.0;
    final num impressions = _analytics['totalImpressions'] ?? 0;
    final num clicks = _analytics['totalClicks'] ?? 0;
    final num conversions = _analytics['totalConversions'] ?? 0;
    final num ctr = _analytics['ctr'] ?? 0;
    final num avgCpc = _analytics['avgCpcRupees'] ?? 0;
    final num avgCpm = _analytics['avgCpmRupees'] ?? 0;
    final num cvr = _analytics['conversionRate'] ?? 0;
    final num cpa = _analytics['cpaRupees'] ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Metric Grid
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildKpiCard('Total Ad Spend', '₹${spendRupees.toStringAsFixed(2)}', Icons.account_balance_wallet_outlined, const Color(0xFF2563EB)),
              _buildKpiCard('Total Impressions', impressions.toString(), Icons.visibility_outlined, const Color(0xFF0D9488)),
              _buildKpiCard('Total Clicks', clicks.toString(), Icons.ads_click_rounded, const Color(0xFFF59E0B)),
              _buildKpiCard('Average CTR', '$ctr%', Icons.percent_rounded, const Color(0xFF10B981)),
              _buildKpiCard('Average CPC', '₹$avgCpc', Icons.price_change_outlined, const Color(0xFF6366F1)),
              _buildKpiCard('Average CPM', '₹$avgCpm', Icons.local_offer_outlined, const Color(0xFF8B5CF6)),
              _buildKpiCard('Total Conversions', conversions.toString(), Icons.check_circle_outline_rounded, const Color(0xFFEC4899)),
              _buildKpiCard('Conversion Rate (CVR)', '$cvr%', Icons.trending_up_rounded, const Color(0xFF14B8A6)),
            ],
          ),
          const SizedBox(height: 24),
          // Highlights Banner
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Performance Summary & Return on Ad Spend (ROAS)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cost per Acquisition (CPA) is ₹$cpa. Your balance automatically adjusts with double-entry ledger postings upon verified ad impressions and clicks. Platform fee commission is settled dynamically to publishers and company network.',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCampaignsTab() {
    final List<dynamic> campaigns = _analytics['campaignStats'] ?? [];
    if (campaigns.isEmpty) {
      return const Center(child: Text('No campaign performance data available for this range.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: campaigns.length,
      itemBuilder: (context, idx) {
        final c = campaigns[idx] as Map<String, dynamic>;
        final String name = c['name'] ?? 'Unnamed Campaign';
        final String status = c['status'] ?? 'ACTIVE';
        final String pricingModel = c['pricingModel'] ?? 'CPM';
        final num bid = c['bidRupees'] ?? 0;
        final num spent = c['spentRupees'] ?? 0;
        final num dailyBudget = c['dailyBudgetRupees'] ?? 0;
        final num totalBudget = c['totalBudgetRupees'] ?? 0;
        final num pct = c['budgetUsedPct'] ?? 0;
        final num imps = c['impressions'] ?? 0;
        final num clks = c['clicks'] ?? 0;
        final num convs = c['conversions'] ?? 0;
        final num ctr = c['ctr'] ?? 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            pricingModel,
                            style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Chip(
                      label: Text(status),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: status == 'ACTIVE' ? const Color(0xFF10B981) : Colors.orange,
                      ),
                      backgroundColor: (status == 'ACTIVE' ? const Color(0xFF10B981) : Colors.orange).withValues(alpha: 0.1),
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Metrics row
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    _buildSubMetric('Spend', '₹$spent'),
                    _buildSubMetric('Daily Budget', '₹$dailyBudget'),
                    _buildSubMetric('Total Budget', '₹$totalBudget'),
                    _buildSubMetric('Bid', '₹$bid'),
                    _buildSubMetric('Impressions', '$imps'),
                    _buildSubMetric('Clicks', '$clks'),
                    _buildSubMetric('CTR', '$ctr%'),
                    _buildSubMetric('Conversions', '$convs'),
                  ],
                ),
                const SizedBox(height: 16),
                // Budget progress
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Budget Utilization: $pct%', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                        Text('₹$spent / ₹$totalBudget', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (pct.toDouble() / 100.0).clamp(0.0, 1.0),
                        backgroundColor: Colors.grey.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          pct > 90 ? Colors.red : const Color(0xFF2563EB),
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCreativesTab() {
    final List<dynamic> creatives = _analytics['creativeStats'] ?? [];
    if (creatives.isEmpty) {
      return const Center(child: Text('No creative poster performance data found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: creatives.length,
      itemBuilder: (context, idx) {
        final crt = creatives[idx] as Map<String, dynamic>;
        final String name = crt['name'] ?? 'Poster #${crt['creativeId'] ?? idx}';
        final String campName = crt['campaignName'] ?? 'Campaign';
        final String format = crt['format'] ?? 'BANNER';
        final int w = crt['width'] ?? 728;
        final int h = crt['height'] ?? 90;
        final String status = crt['status'] ?? 'APPROVED';
        final num imps = crt['impressions'] ?? 0;
        final num clks = crt['clicks'] ?? 0;
        final num ctr = crt['ctr'] ?? 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.image_outlined, color: Color(0xFF2563EB)),
            ),
            title: Row(
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('${w}x$h $format', style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
            subtitle: Text('Campaign: $campName | Status: $status'),
            trailing: Wrap(
              spacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildSubMetric('Impressions', '$imps'),
                _buildSubMetric('Clicks', '$clks'),
                _buildSubMetric('CTR', '$ctr%'),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF2563EB)),
                  tooltip: 'Edit Creative Poster',
                  onPressed: () {
                    showUploadCreativePosterDialog(
                      context,
                      campaignId: crt['campaignId'] ?? '',
                      existingCreative: {
                        'id': crt['creativeId'],
                        'creativeId': crt['creativeId'],
                        'campaignId': crt['campaignId'],
                        'name': crt['name'],
                        'width': crt['width'],
                        'height': crt['height'],
                        'format': crt['format'],
                        'imageUrl': crt['imageUrl'],
                        'status': crt['status'],
                      },
                      onCreated: _load,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConversionsTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Create Conversion Action'),
        onPressed: _showAddConversionDialog,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Informational Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.track_changes_rounded, color: Color(0xFF60A5FA), size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Conversion Goals & Tracking Pixel Studio',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Accurately measure Return on Ad Spend (ROAS), customer purchases, and leads. Copy the zero-JS 1x1 sandboxed <iframe> tracking embed tag and place it into your purchase confirmation or thank-you page.',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New Goal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onPressed: _showAddConversionDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (_conversionActions.isEmpty)
            Card(
              elevation: 0,
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.track_changes_outlined, size: 48, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No conversion goals created yet.',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create your first conversion action (e.g. Purchase, Sign-up, Lead) to generate your attribution tracking pixel.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Create Conversion Goal'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _showAddConversionDialog,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ..._conversionActions.map((a) {
              final String goalId = (a['id'] ?? '').toString();
              final String name = (a['name'] ?? 'Conversion Goal').toString();
              final String cat = (a['category'] ?? 'PURCHASE').toString().toUpperCase();

              // Determine campaign ID
              String selectedCampId = _goalCampaignSelections[goalId] ?? '';
              if (selectedCampId.isEmpty) {
                // If the stored pixel code already has a campaign ID, use it
                final rawCode = (a['pixelCode'] ?? '').toString();
                final match = RegExp(r'campaignId=([^&"]+)').firstMatch(rawCode);
                if (match != null && match.group(1) != '{CAMPAIGN_ID}') {
                  selectedCampId = match.group(1)!;
                } else if (_campaigns.isNotEmpty) {
                  selectedCampId = _campaigns.first['id'] as String;
                } else {
                  selectedCampId = '{CAMPAIGN_ID}';
                }
              }

              final int currentFormat = _goalFormatTab[goalId] ?? 0;

              // Generate snippets
              final String origin = ApiService.backendOrigin;
              final String iframeSnippet = '<iframe src="$origin/t/conv?campaignId=$selectedCampId&action=$cat" width="1" height="1" frameborder="0" scrolling="no" style="display:none;border:none;width:1px;height:1px;"></iframe>';
              final String imgSnippet = '<img src="$origin/t/conv?campaignId=$selectedCampId&action=$cat" width="1" height="1" border="0" alt="" style="display:none;" />';
              final String jsSnippet = '<script>\n  // Vistara Ads Conversion Event\n  fetch("$origin/t/conv?campaignId=$selectedCampId&action=$cat", { method: "GET", mode: "no-cors" });\n</script>';
              final String s2sSnippet = 'curl -X GET "$origin/t/conv?campaignId=$selectedCampId&action=$cat&valueMicros=100000000"';

              final String activeSnippet = currentFormat == 0
                  ? iframeSnippet
                  : (currentFormat == 1 ? imgSnippet : (currentFormat == 2 ? jsSnippet : s2sSnippet));

              return Card(
                margin: const EdgeInsets.only(bottom: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.track_changes_rounded, color: Color(0xFF2563EB), size: 22),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 2),
                                  Text('Goal ID: $goalId', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: Text(
                                  cat,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),

                      // Campaign Selector & Quick Copy Row
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Target Campaign Attribution:',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.copy_rounded, size: 14),
                                  label: Text('Copy Campaign ID: $selectedCampId'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF2563EB),
                                    side: const BorderSide(color: Color(0xFF93C5FD)),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: selectedCampId));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Campaign ID "$selectedCampId" copied to clipboard!'),
                                        backgroundColor: const Color(0xFF10B981),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_campaigns.isNotEmpty)
                              InputDecorator(
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                  labelText: 'Select Campaign to Auto-Inject ID into Tag',
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _campaigns.any((c) => c['id'] == selectedCampId) ? selectedCampId : '{CAMPAIGN_ID}',
                                    isDense: true,
                                    isExpanded: true,
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: '{CAMPAIGN_ID}',
                                        child: Text('{CAMPAIGN_ID} (Dynamic placeholder - replace per campaign)'),
                                      ),
                                      ..._campaigns.map((c) => DropdownMenuItem<String>(
                                        value: c['id'] as String,
                                        child: Text('${c['name']} (ID: ${c['id']})'),
                                      )),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _goalCampaignSelections[goalId] = val;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              )
                            else
                              const Text(
                                'No campaigns detected. You can use {CAMPAIGN_ID} placeholder or create a campaign.',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Format Toggle (Tabs)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('1x1 Iframe Embed (Zero JS • Recommended)'),
                              selected: currentFormat == 0,
                              selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: currentFormat == 0 ? FontWeight.bold : FontWeight.normal,
                                color: currentFormat == 0 ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                              ),
                              onSelected: (val) {
                                if (val) setState(() => _goalFormatTab[goalId] = 0);
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('1x1 Image Tag'),
                              selected: currentFormat == 1,
                              selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: currentFormat == 1 ? FontWeight.bold : FontWeight.normal,
                                color: currentFormat == 1 ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                              ),
                              onSelected: (val) {
                                if (val) setState(() => _goalFormatTab[goalId] = 1);
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('JavaScript Fetch / Beacon'),
                              selected: currentFormat == 2,
                              selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: currentFormat == 2 ? FontWeight.bold : FontWeight.normal,
                                color: currentFormat == 2 ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                              ),
                              onSelected: (val) {
                                if (val) setState(() => _goalFormatTab[goalId] = 2);
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Server-to-Server (cURL)'),
                              selected: currentFormat == 3,
                              selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: currentFormat == 3 ? FontWeight.bold : FontWeight.normal,
                                color: currentFormat == 3 ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                              ),
                              onSelected: (val) {
                                if (val) setState(() => _goalFormatTab[goalId] = 3);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Code Display Container
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: SelectableText(
                          activeSnippet,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: Color(0xFF38BDF8),
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Action Buttons Row
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: Text(currentFormat == 0 ? 'Copy Iframe Snippet' : (currentFormat == 1 ? 'Copy Image Tag' : 'Copy Code Snippet')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: activeSnippet));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(currentFormat == 0 ? 'Conversion tracking <iframe> copied to clipboard!' : 'Code snippet copied to clipboard!'),
                                  backgroundColor: const Color(0xFF10B981),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.copy_all_rounded, size: 16),
                            label: const Text('Copy Campaign ID Only'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: selectedCampId));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Campaign ID "$selectedCampId" copied to clipboard!'),
                                  backgroundColor: const Color(0xFF10B981),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.play_circle_outline_rounded, size: 16, color: Color(0xFF059669)),
                            label: const Text('Test Fire Conversion', style: TextStyle(color: Color(0xFF059669))),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF6EE7B7)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                            onPressed: () async {
                              final campToFire = selectedCampId == '{CAMPAIGN_ID}'
                                  ? (_campaigns.isNotEmpty ? _campaigns.first['id'] as String : 'cmp_demo_001')
                                  : selectedCampId;
                              final ok = await apiService.fireTestConversion(campaignId: campToFire, action: cat);
                              if (!mounted) return;
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Test conversion fired & recorded for $campToFire ($cat)!'),
                                    backgroundColor: const Color(0xFF10B981),
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                                _load();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Failed to test fire conversion. Check server connectivity.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Implementation Guide
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF16A34A), size: 18),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Integration Tip: Paste this 1x1 <iframe> tag into your checkout success, invoice, or thank-you page right before </body>. It runs sandboxed with zero JavaScript overhead and attributes orders to your ad clicks instantly.',
                                style: TextStyle(color: Color(0xFF166534), fontSize: 12, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildDailyTrendsTab() {
    final List<dynamic> trends = _analytics['dailyTrends'] ?? [];
    if (trends.isEmpty) {
      return const Center(child: Text('No daily trend data available for this range.'));
    }

    // Determine max impressions for relative progress bars
    num maxImps = 1;
    for (var t in trends) {
      if ((t['impressions'] ?? 0) > maxImps) maxImps = t['impressions'];
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: trends.length,
      itemBuilder: (context, idx) {
        final t = trends[idx] as Map<String, dynamic>;
        final String date = t['date'] ?? '';
        final String label = t['label'] ?? '';
        final num imps = t['impressions'] ?? 0;
        final num clks = t['clicks'] ?? 0;
        final num spendMicros = t['spendMicros'] ?? 0;
        final double spendRupees = spendMicros / 1000000.0;
        final double ratio = (imps.toDouble() / maxImps.toDouble()).clamp(0.0, 1.0);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(date, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Text('₹${spendRupees.toStringAsFixed(2)} spent', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: Colors.grey.withValues(alpha: 0.15),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D9488)),
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text('$imps imps', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    const SizedBox(width: 16),
                    Text('$clks clicks', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
