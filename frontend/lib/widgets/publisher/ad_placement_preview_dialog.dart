import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';

class AdPlacementPreviewDialog extends StatelessWidget {
  final Map<String, dynamic> placement;
  final Map<String, dynamic>? property;

  const AdPlacementPreviewDialog({super.key, required this.placement, this.property});

  @override
  Widget build(BuildContext context) {
    final int width = placement['width'] ?? 300;
    final int height = placement['height'] ?? 250;
    final floorCpm = ((placement['floorCpmMicros'] ?? 10000000) / 1000000.0).toStringAsFixed(2);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 780,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      child: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live Ad Unit Preview: ${placement['name'] ?? 'Banner'}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Dimensions: ${width}x$height px • Format: ${placement['format']} • ID: ${placement['id']}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 24),
            const Text(
              'Real-Time Auction & Ad Delivery Simulation',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 4),
            Text(
              'This preview requests an advertisement from the Vistara Ad Server for placement "${placement['name']}" at minimum floor ₹$floorCpm CPM.',
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            // Live Ad Box
            Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: width.toDouble().clamp(100.0, 700.0),
                  maxHeight: height.toDouble().clamp(50.0, 360.0),
                ),
                width: width.toDouble(),
                height: height.toDouble(),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: FutureBuilder<Map<String, dynamic>>(
                  future: apiService.serveAdPreview(placement['id'], width, height),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final data = snapshot.data ?? {};
                    final creative = data['creative'] as Map<String, dynamic>?;

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: height < 90 ? 4 : 8,
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: creative != null
                                    ? (height < 100 && width >= 200
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              if (creative['imageUrl'] != null && creative['imageUrl'].toString().isNotEmpty)
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(4),
                                                  child: Image.network(
                                                    creative['imageUrl'],
                                                    width: (height - 16).toDouble().clamp(24.0, 48.0),
                                                    height: (height - 16).toDouble().clamp(24.0, 48.0),
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (ctx, err, stack) => const Icon(Icons.campaign, size: 24, color: Color(0xFF2563EB)),
                                                  ),
                                                )
                                              else
                                                const Icon(Icons.campaign, size: 24, color: Color(0xFF2563EB)),
                                              const SizedBox(width: 8),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    creative['title'] ?? 'Sponsored Campaign',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B)),
                                                  ),
                                                  Text(
                                                    creative['description'] ?? 'Discover premium offerings from our verified partner network.',
                                                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              if (creative['imageUrl'] != null && creative['imageUrl'].toString().isNotEmpty)
                                                SizedBox(
                                                  height: (height * 0.4).clamp(30.0, 120.0),
                                                  child: Image.network(
                                                    creative['imageUrl'],
                                                    fit: BoxFit.contain,
                                                    errorBuilder: (ctx, err, stack) => Icon(Icons.image, size: 40, color: Colors.blue.shade300),
                                                  ),
                                                )
                                              else
                                                Icon(Icons.campaign, size: height > 100 ? 36 : 20, color: const Color(0xFF2563EB)),
                                              const SizedBox(height: 4),
                                              Text(
                                                creative['title'] ?? 'Sponsored Campaign',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: height > 100 ? 14 : 11,
                                                  color: const Color(0xFF1E293B),
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              if (height >= 90) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  creative['description'] ?? 'Discover premium offerings from our verified partner network.',
                                                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                              if (height >= 140) ...[
                                                const SizedBox(height: 6),
                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: const Color(0xFF2563EB),
                                                    foregroundColor: Colors.white,
                                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                                  ),
                                                  onPressed: () {},
                                                  child: const Text('Learn More'),
                                                ),
                                              ],
                                            ],
                                          ))
                                    : (height < 100 && width >= 200
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.ad_units, size: 24, color: Color(0xFF2563EB)),
                                              const SizedBox(width: 8),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    placement['name'] ?? 'Ad Placement Unit',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                                  ),
                                                  Text(
                                                    '${width}x$height px • Ready to receive live bids',
                                                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.ad_units, size: height > 160 ? 32 : 22, color: const Color(0xFF2563EB)),
                                              const SizedBox(height: 4),
                                              Text(
                                                placement['name'] ?? 'Ad Placement Unit',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                                textAlign: TextAlign.center,
                                              ),
                                              Text(
                                                '${width}x$height px • Ready to receive live bids',
                                                style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          )),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: const Text(
                              'Ads by Vistara',
                              style: TextStyle(fontSize: 8, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Telemetry box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTelemetryItem('Delivery Engine', 'Vistara Ad Server v2.4'),
                  _buildTelemetryItem('Auction Model', 'First-Price CPM'),
                  _buildTelemetryItem('Floor Price', '₹$floorCpm CPM'),
                  _buildTelemetryItem('Engine Status', '200 OK • ACTIVE'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy Embed Code'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                  onPressed: () async {
                    final code = await apiService.getPlacementCode(placement['id']);
                    final snippet = code['directHtmlSnippet'] ?? code['jsTagSnippet'] ?? '';
                    Clipboard.setData(ClipboardData(text: snippet));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Embed code copied to clipboard!'),
                          backgroundColor: Color(0xFF10B981),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
      ],
    );
  }
}
