import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlacementPreset {
  final String label;
  final String defaultName;
  final String format;
  final int width;
  final int height;
  const PlacementPreset(this.label, this.defaultName, this.format, this.width, this.height);
}

const List<PlacementPreset> kPlacementPresets = [
  PlacementPreset('Medium Rectangle (300 x 250)', 'Sidebar Medium Rectangle', 'BANNER', 300, 250),
  PlacementPreset('Leaderboard Banner (728 x 90)', 'Header Leaderboard Banner', 'BANNER', 728, 90),
  PlacementPreset('Half-Page Poster (300 x 600)', 'Sidebar Half-Page Poster', 'BANNER', 300, 600),
  PlacementPreset('Billboard Poster (970 x 250)', 'Top Billboard Poster', 'BANNER', 970, 250),
  PlacementPreset('Wide Skyscraper (160 x 600)', 'Right Skyscraper Tower', 'BANNER', 160, 600),
  PlacementPreset('Mobile Leaderboard (320 x 50)', 'Mobile Sticky Banner', 'BANNER', 320, 50),
  PlacementPreset('Large Mobile Banner (320 x 100)', 'Mobile Large Banner', 'BANNER', 320, 100),
  PlacementPreset('Large Rectangle (336 x 280)', 'Content Large Rectangle', 'BANNER', 336, 280),
  PlacementPreset('Square Poster (250 x 250)', 'Square Grid Poster', 'BANNER', 250, 250),
  PlacementPreset('Custom Dimensions', 'Custom Ad Slot', 'BANNER', 0, 0),
];

class PlacementCodeDialog extends StatelessWidget {
  final Map<String, dynamic> placement;
  final Map<String, dynamic> code;

  const PlacementCodeDialog({super.key, required this.placement, required this.code});

  @override
  Widget build(BuildContext context) {
    final directHtml = code['directHtmlSnippet'] ?? '';
    final jsSnippet = code['jsTagSnippet'] ?? '';
    final flutterSnippet = code['flutterSdkSnippet'] ?? '';
    final curlSnippet = code['restCurlSnippet'] ?? '';

    return DefaultTabController(
      length: 4,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 720,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.code, color: Color(0xFF2563EB)),
                            const SizedBox(width: 8),
                            Text(
                              placement['name'] ?? 'Ad Slot',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Size: ${placement['width']}x${placement['height']} • Format: ${placement['format']} • ID: ${placement['id']}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        if ((code['publisherApiToken'] ?? '').toString().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.key_rounded, size: 12, color: Color(0xFF4F46E5)),
                                const SizedBox(width: 4),
                                Text(
                                  'Auth Token: ${code['publisherApiToken']}',
                                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF4F46E5), fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 24),
              const TabBar(
                isScrollable: true,
                labelColor: Color(0xFF2563EB),
                unselectedLabelColor: Color(0xFF64748B),
                indicatorColor: Color(0xFF2563EB),
                tabs: [
                  Tab(icon: Icon(Icons.web), text: 'Direct <iframe>'),
                  Tab(icon: Icon(Icons.javascript), text: 'HTML + JS Tag'),
                  Tab(icon: Icon(Icons.phone_android), text: 'Flutter SDK'),
                  Tab(icon: Icon(Icons.terminal), text: 'REST cURL'),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: TabBarView(
                  children: [
                    _buildCodeTab(
                      context,
                      title: 'Direct <iframe> (Recommended for zero-JS sites)',
                      description: 'Embed directly into WordPress, Wix, Webflow, Shopify, or raw HTML. Renders automatically with impression and click tracking.',
                      code: directHtml,
                    ),
                    _buildCodeTab(
                      context,
                      title: 'Asynchronous JavaScript Tag',
                      description: 'Place the <div> in your HTML layout and include the script tag once before </body> or in <head>.',
                      code: jsSnippet,
                    ),
                    _buildCodeTab(
                      context,
                      title: 'Flutter Mobile & Web Widget',
                      description: 'Use the VistaraBannerAd widget in your Flutter application widget tree.',
                      code: flutterSnippet,
                    ),
                    _buildCodeTab(
                      context,
                      title: 'REST API Request (cURL)',
                      description: 'Direct HTTP endpoint for custom native mobile apps, game engines, or server-side ad rendering.',
                      code: curlSnippet,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeTab(BuildContext context, {required String title, required String description, required String code}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 4),
        Text(description, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        const SizedBox(height: 10),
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
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Color(0xFF38BDF8),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Copy Embed Code'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Embed code copied to clipboard!'),
                    backgroundColor: Color(0xFF10B981),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
