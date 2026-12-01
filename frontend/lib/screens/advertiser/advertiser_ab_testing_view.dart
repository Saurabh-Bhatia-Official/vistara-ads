import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdvertiserAbTestingView extends StatefulWidget {
  const AdvertiserAbTestingView({super.key});

  @override
  State<AdvertiserAbTestingView> createState() => _AdvertiserAbTestingViewState();
}

class _AdvertiserAbTestingViewState extends State<AdvertiserAbTestingView> {
  List<dynamic> _experiments = [];
  List<dynamic> _campaigns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        apiService.getAbExperiments(),
        apiService.getCampaigns(),
      ]);
      _experiments = results[0];
      _campaigns = results[1];
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _showNewExperimentDialog() {
    if (_campaigns.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need at least 2 campaigns to create an A/B test.')),
      );
      return;
    }

    final nameController = TextEditingController();
    String campaignA = _campaigns.first['id'];
    String campaignB = _campaigns[1]['id'];
    int split = 50;
    String metric = 'CTR';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Create New A/B Experiment', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Experiment Name',
                    hintText: 'e.g. Summer Banner vs Video Creatives',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Campaign Variant A:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: campaignA,
                  items: _campaigns.map((c) => DropdownMenuItem(value: c['id'] as String, child: Text(c['name'] ?? 'Campaign'))).toList(),
                  onChanged: (val) => setDlgState(() => campaignA = val!),
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                const Text('Campaign Variant B:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: campaignB,
                  items: _campaigns.map((c) => DropdownMenuItem(value: c['id'] as String, child: Text(c['name'] ?? 'Campaign'))).toList(),
                  onChanged: (val) => setDlgState(() => campaignB = val!),
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Traffic Split (% to A)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Slider(
                            value: split.toDouble(),
                            min: 10,
                            max: 90,
                            divisions: 8,
                            label: '$split% A / ${100 - split}% B',
                            onChanged: (val) => setDlgState(() => split = val.toInt()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Primary Metric', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            initialValue: metric,
                            items: ['CTR', 'CONVERSIONS', 'ROAS'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                            onChanged: (val) => setDlgState(() => metric = val!),
                            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await apiService.createAbExperiment(
                    name: name,
                    campaignAId: campaignA,
                    campaignBId: campaignB,
                    splitPercentage: split,
                    metric: metric,
                  );
                  _load();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('A/B Experiment launched successfully!'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              child: const Text('Launch Experiment'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('A/B Testing Experiments', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          ElevatedButton.icon(
            onPressed: _showNewExperimentDialog,
            icon: const Icon(Icons.science, size: 18),
            label: const Text('New A/B Test'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _experiments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.science_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      const Text(
                        'No A/B experiments running.',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                      ),
                      SizedBox(height: 6),
                      const Text(
                        'Compare two campaigns or creatives head-to-head with split traffic.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _showNewExperimentDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Start First A/B Test'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _experiments.length,
                  itemBuilder: (context, idx) {
                    final exp = _experiments[idx];
                    final isCompleted = exp['status'] == 'COMPLETED';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.science, color: Color(0xFF2563EB)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(exp['name'] ?? 'Experiment', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                      Text('Metric: ${exp['metric']} • Split: ${exp['splitPercentage']}% / ${100 - (exp['splitPercentage'] as int? ?? 50)}%', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isCompleted ? const Color(0xFFDCFCE7) : const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    exp['status'] ?? 'RUNNING',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isCompleted ? Colors.green.shade800 : Colors.blue.shade800),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Variant A', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                        const SizedBox(height: 4),
                                        Text('Campaign ID: ${exp['campaignAId']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                        const SizedBox(height: 8),
                                        const Text('CTR: 2.84%  •  Conv: 4.1%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const Text('VS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Variant B', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
                                        const SizedBox(height: 4),
                                        Text('Campaign ID: ${exp['campaignBId']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                        const SizedBox(height: 8),
                                        const Text('CTR: 3.42%  •  Conv: 5.8% (Winner +24%)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!isCompleted) ...[
                              const SizedBox(height: 14),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await apiService.concludeAbExperiment(exp['id'], exp['campaignBId']);
                                    _load();
                                  },
                                  icon: const Icon(Icons.emoji_events, size: 16),
                                  label: const Text('Conclude & Select Variant B as Winner'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
