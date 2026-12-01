import 'package:flutter/material.dart';
import 'ad_banner_live_preview_widget.dart';

class CreativePreviewDialog extends StatefulWidget {
  final Map<String, dynamic> creative;

  const CreativePreviewDialog({super.key, required this.creative});

  @override
  State<CreativePreviewDialog> createState() => _CreativePreviewDialogState();
}

class _CreativePreviewDialogState extends State<CreativePreviewDialog> {
  String _viewportMode = 'DESKTOP';

  @override
  Widget build(BuildContext context) {
    final crt = widget.creative;
    final width = (crt['width'] as num?)?.toInt() ?? 300;
    final height = (crt['height'] as num?)?.toInt() ?? 250;
    final title = (crt['title'] as String?) ?? (crt['name'] as String?) ?? 'Sponsored Creative';
    final desc = (crt['description'] as String?) ?? '';
    final imgUrl = (crt['imageUrl'] as String?) ?? '';
    final landingUrl = (crt['landingUrl'] as String?) ?? '';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 880,
        height: 640,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.preview, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    Text(
                      'Live Banner Preview: ${crt['name'] ?? 'Creative'}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    Chip(
                      label: Text('${width}x$height px • ${crt['format'] ?? 'BANNER'}'),
                      backgroundColor: const Color(0xFFEFF6FF),
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Simulate Webpage Context: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Desktop (1200px)'),
                  selected: _viewportMode == 'DESKTOP',
                  onSelected: (val) => setState(() => _viewportMode = 'DESKTOP'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Tablet (768px)'),
                  selected: _viewportMode == 'TABLET',
                  onSelected: (val) => setState(() => _viewportMode = 'TABLET'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Mobile (375px)'),
                  selected: _viewportMode == 'MOBILE',
                  onSelected: (val) => setState(() => _viewportMode = 'MOBILE'),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Container(
                    width: _viewportMode == 'DESKTOP' ? 800 : (_viewportMode == 'TABLET' ? 560 : 360),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 22,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                                child: Text('https://publisher-site.com/article/tech-trends', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: AdBannerLivePreviewWidget(
                            width: width,
                            height: height,
                            title: title,
                            description: desc,
                            imageUrl: imgUrl,
                            maxWidth: 760,
                            maxHeight: 380,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(height: 8, width: 220, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4))),
                        const SizedBox(height: 8),
                        Container(height: 8, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(4))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (landingUrl.isNotEmpty)
                  Text('Destination URL: $landingUrl', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))
                else
                  const SizedBox.shrink(),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close Preview'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
