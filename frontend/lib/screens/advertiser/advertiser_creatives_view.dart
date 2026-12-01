import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../widgets/advertiser/creative_preview_dialog.dart';
import '../../widgets/advertiser/upload_creative_poster_dialog.dart';

class AdvertiserCreativesView extends StatefulWidget {
  const AdvertiserCreativesView({super.key});

  @override
  State<AdvertiserCreativesView> createState() => _AdvertiserCreativesViewState();
}

class _AdvertiserCreativesViewState extends State<AdvertiserCreativesView> {
  List<dynamic> _campaigns = [];
  List<dynamic> _creatives = [];
  String? _selectedCampId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _campaigns = await apiService.getCampaigns();
      if (_campaigns.isNotEmpty) {
        _selectedCampId = _campaigns.first['id'];
        _creatives = await apiService.getCreatives(_selectedCampId!);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _showPreviewModal(Map<String, dynamic> crt) {
    showDialog(
      context: context,
      builder: (ctx) => CreativePreviewDialog(creative: crt),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _selectedCampId != null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Publish Creative Poster'),
              onPressed: () => _showAddCreativeDialog(),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Top Hero Studio Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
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
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ad Creatives & Poster Studio',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Upload your campaign posters, image banners, and display creatives. Preview real-time ad rendering across web/mobile formats and grab embed tags.',
                              style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedCampId != null) ...[
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.cloud_upload_rounded),
                          label: const Text('Upload New Poster'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1D4ED8),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            textStyle: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _showAddCreativeDialog(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (_campaigns.isNotEmpty)
                  Row(
                    children: [
                      const Text('Campaign: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _selectedCampId,
                        items: _campaigns.map<DropdownMenuItem<String>>((c) {
                          return DropdownMenuItem(value: c['id'], child: Text(c['name']));
                        }).toList(),
                        onChanged: (val) async {
                          if (val != null) {
                            setState(() => _selectedCampId = val);
                            final crts = await apiService.getCreatives(val);
                            setState(() => _creatives = crts);
                          }
                        },
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (_creatives.isEmpty)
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
                              child: const Icon(Icons.add_photo_alternate_outlined, size: 48, color: Color(0xFF2563EB)),
                            ),
                            const SizedBox(height: 16),
                            const Text('No creative posters published for this campaign yet.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            const Text('Upload your banner file (PNG, JPG, WebP, GIF) or pick from stock creative templates to start serving ads.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
                            const SizedBox(height: 20),
                            if (_selectedCampId != null)
                              ElevatedButton.icon(
                                icon: const Icon(Icons.cloud_upload_rounded),
                                label: const Text('Upload First Ad Poster'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                ),
                                onPressed: () => _showAddCreativeDialog(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ..._creatives.map((crt) {
                    final imgUrl = crt['imageUrl'] as String?;
                    final hasImage = imgUrl != null && imgUrl.trim().isNotEmpty;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hasImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imgUrl,
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 84,
                                    height: 84,
                                    color: const Color(0xFFF1F5F9),
                                    child: const Icon(Icons.broken_image, color: Colors.grey),
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.ad_units, color: Color(0xFF2563EB), size: 36),
                              ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          crt['title'] != null && crt['title'].toString().isNotEmpty
                                              ? crt['title']
                                              : (crt['name'] ?? 'Creative Poster'),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          crt['status'] ?? 'ACTIVE',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    crt['description'] ?? '',
                                    style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 12,
                                    runSpacing: 10,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          Chip(
                                            label: Text('${crt["format"] ?? "BANNER"} • ${crt["width"]}x${crt["height"]} px'),
                                            padding: EdgeInsets.zero,
                                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            labelStyle: const TextStyle(fontSize: 11),
                                          ),
                                          if (crt['landingUrl'] != null && crt['landingUrl'].toString().isNotEmpty)
                                            Chip(
                                              avatar: const Icon(Icons.link, size: 14),
                                              label: ConstrainedBox(
                                                constraints: const BoxConstraints(maxWidth: 180),
                                                child: Text(
                                                  crt['landingUrl'],
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              padding: EdgeInsets.zero,
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              labelStyle: const TextStyle(fontSize: 11),
                                            ),
                                        ],
                                      ),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          OutlinedButton.icon(
                                            icon: const Icon(Icons.edit_outlined, size: 16),
                                            label: const Text('Edit Creative'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFF2563EB),
                                              side: const BorderSide(color: Color(0xFF2563EB)),
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            ),
                                            onPressed: () => _showEditCreativeDialog(crt),
                                          ),
                                          ElevatedButton.icon(
                                            icon: const Icon(Icons.visibility_outlined, size: 16),
                                            label: const Text('Live Preview'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF2563EB),
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            ),
                                            onPressed: () => _showPreviewModal(crt),
                                          ),
                                        ],
                                      ),
                                    ],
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

  void _showEditCreativeDialog(Map<String, dynamic> crt) {
    showUploadCreativePosterDialog(
      context,
      campaignId: crt['campaignId'] ?? _selectedCampId ?? '',
      existingCreative: crt,
      onCreated: () async {
        if (_selectedCampId != null) {
          final crts = await apiService.getCreatives(_selectedCampId!);
          setState(() => _creatives = crts);
        }
      },
    );
  }

  void _showAddCreativeDialog() {
    if (_selectedCampId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or create a campaign first.')),
      );
      return;
    }
    showUploadCreativePosterDialog(
      context,
      campaignId: _selectedCampId!,
      onCreated: () async {
        final crts = await apiService.getCreatives(_selectedCampId!);
        setState(() => _creatives = crts);
      },
    );
  }
}
