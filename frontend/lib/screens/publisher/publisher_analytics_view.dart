import 'package:flutter/material.dart';

class PublisherAnalyticsView extends StatefulWidget {
  const PublisherAnalyticsView({super.key});

  @override
  State<PublisherAnalyticsView> createState() => _PublisherAnalyticsViewState();
}

class _PublisherAnalyticsViewState extends State<PublisherAnalyticsView> {
  String _selectedRange = 'Last 7 Days';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Traffic & Revenue Analytics', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          DropdownButton<String>(
            value: _selectedRange,
            underline: const SizedBox(),
            items: ['Today', 'Last 7 Days', 'Last 30 Days', 'This Month'].map((r) {
              return DropdownMenuItem(value: r, child: Text(r));
            }).toList(),
            onChanged: (val) => setState(() => _selectedRange = val ?? 'Last 7 Days'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPI Summary Cards
            Row(
              children: [
                Expanded(child: _kpiCard('Ad Requests', '1.42 M', Icons.call_made, Colors.blue)),
                const SizedBox(width: 16),
                Expanded(child: _kpiCard('Filled Impressions', '1.28 M', Icons.visibility, Colors.green)),
                const SizedBox(width: 16),
                Expanded(child: _kpiCard('Clicks (Valid)', '38,420', Icons.touch_app, Colors.purple)),
                const SizedBox(width: 16),
                Expanded(child: _kpiCard('Avg. eCPM', '₹ 58.70', Icons.trending_up, Colors.orange)),
              ],
            ),
            const SizedBox(height: 24),

            // Geographic Breakdown & Device Distribution
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Geo Analytics
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Geographic Traffic Distribution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Icon(Icons.public, color: Color(0xFF2563EB)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _barProgress('India (IN)', 0.64, '64% (819K Impr)', '₹ 48,150', Colors.blue),
                          _barProgress('United States (US)', 0.18, '18% (230K Impr)', '₹ 22,400', Colors.indigo),
                          _barProgress('United Kingdom (GB)', 0.08, '8% (102K Impr)', '₹ 8,900', Colors.teal),
                          _barProgress('United Arab Emirates (AE)', 0.06, '6% (76K Impr)', '₹ 5,200', Colors.amber.shade800),
                          _barProgress('Other Regions', 0.04, '4% (51K Impr)', '₹ 3,100', Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Device & Traffic Quality
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Device & Traffic Quality', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Icon(Icons.devices, color: Color(0xFF7C3AED)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _barProgress('Mobile Web & Apps', 0.68, '68% (870K Impr)', 'eCPM ₹ 62.4', Colors.purple),
                          _barProgress('Desktop Browsers', 0.27, '27% (345K Impr)', 'eCPM ₹ 54.1', Colors.blue),
                          _barProgress('Tablets & Connected Devices', 0.05, '5% (64K Impr)', 'eCPM ₹ 49.8', Colors.teal),
                          const Divider(height: 24),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.shield_outlined, color: Colors.green, size: 22),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Traffic Quality Score: 99.8%', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                                      Text('Only 0.04% invalid clicks filtered by Fraud Detection Engine. Your account is in pristine standing.', style: TextStyle(fontSize: 11, color: Color(0xFF166534))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String title, String val, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ],
        ),
      ),
    );
  }

  Widget _barProgress(String label, double val, String subtitle, String trailing, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text(trailing, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: val, color: color, backgroundColor: Colors.grey.shade200, minHeight: 6),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
