import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../publisher/placement_code_dialog.dart';
import 'ad_banner_live_preview_widget.dart';

void showUploadCreativePosterDialog(
  BuildContext context, {
  required String campaignId,
  String? campaignName,
  Map<String, dynamic>? existingCreative,
  VoidCallback? onCreated,
}) {
  final bool isEditing = existingCreative != null;
  PlacementPreset selectedSize = kPlacementPresets.first;
  PosterSample selectedSample = kPosterSamples.first;

  if (isEditing) {
    final int ew = existingCreative['width'] is int
        ? existingCreative['width']
        : int.tryParse(existingCreative['width']?.toString() ?? '300') ?? 300;
    final int eh = existingCreative['height'] is int
        ? existingCreative['height']
        : int.tryParse(existingCreative['height']?.toString() ?? '250') ?? 250;
    for (var p in kPlacementPresets) {
      if (p.width == ew && p.height == eh) {
        selectedSize = p;
        break;
      }
    }
  }

  final nameCtrl = TextEditingController(
      text: isEditing
          ? (existingCreative['name'] ?? '')
          : 'Creative - ${selectedSize.width}x${selectedSize.height}');
  final titleCtrl = TextEditingController(
      text: isEditing ? (existingCreative['title'] ?? '') : selectedSample.title);
  final descCtrl = TextEditingController(
      text: isEditing ? (existingCreative['description'] ?? '') : selectedSample.desc);
  final imageCtrl = TextEditingController(
      text: isEditing ? (existingCreative['imageUrl'] ?? '') : selectedSample.imageUrl);
  final linkCtrl = TextEditingController(
      text: isEditing
          ? (existingCreative['landingUrl'] ?? '')
          : 'https://example.com/product');
  final widthCtrl = TextEditingController(
      text: isEditing
          ? (existingCreative['width']?.toString() ?? '300')
          : selectedSize.width.toString());
  final heightCtrl = TextEditingController(
      text: isEditing
          ? (existingCreative['height']?.toString() ?? '250')
          : selectedSize.height.toString());
  String selectedFormat = isEditing
      ? (existingCreative['format'] ?? selectedSize.format)
      : selectedSize.format;
  String selectedStatus = isEditing ? (existingCreative['status'] ?? 'APPROVED') : 'APPROVED';

  Uint8List? localImageBytes;
  String? uploadedFileName;
  bool isUploading = false;

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Row(
          children: [
            Icon(isEditing ? Icons.edit_note_rounded : Icons.add_photo_alternate,
                color: const Color(0xFF2563EB)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isEditing
                    ? 'Edit Creative Poster: ${existingCreative['name'] ?? ''}'
                    : (campaignName != null
                        ? 'Upload Poster for: $campaignName'
                        : 'Upload Creative Banner & Poster'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Chip(
              label: Text('${widthCtrl.text}x${heightCtrl.text} px'),
              backgroundColor: const Color(0xFFEFF6FF),
            ),
          ],
        ),
        content: SizedBox(
            width: 880,
            child: SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Configuration & File Upload
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('1. Banner Size Preset', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<PlacementPreset>(
                          initialValue: selectedSize,
                          isExpanded: true,
                          decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                          items: kPlacementPresets.map((p) => DropdownMenuItem(value: p, child: Text(p.label))).toList(),
                          onChanged: (p) {
                            if (p != null) {
                              setDialogState(() {
                                selectedSize = p;
                                if (p.width > 0) {
                                  widthCtrl.text = p.width.toString();
                                  heightCtrl.text = p.height.toString();
                                  nameCtrl.text = 'Creative - ${p.width}x${p.height}';
                                }
                                selectedFormat = p.format;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        const Text('2. Banner Image (Upload File or Select Preset)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        // Direct File Upload Button
                        OutlinedButton.icon(
                          icon: isUploading
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : Icon(uploadedFileName != null ? Icons.check_circle : Icons.upload_file, color: uploadedFileName != null ? Colors.green : const Color(0xFF2563EB)),
                          label: Text(
                            uploadedFileName != null
                                ? 'Uploaded: $uploadedFileName'
                                : 'Choose Banner File (PNG, JPG, WebP, SVG)',
                            style: TextStyle(color: uploadedFileName != null ? Colors.green.shade800 : const Color(0xFF2563EB), fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            side: BorderSide(color: uploadedFileName != null ? Colors.green : const Color(0xFF2563EB)),
                            backgroundColor: uploadedFileName != null ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
                          ),
                          onPressed: isUploading
                              ? null
                              : () async {
                                  final files = await FilePicker.pickFiles(
                                    type: FileType.custom,
                                    allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'gif', 'svg'],
                                  );
                                  if (files.isNotEmpty) {
                                    final file = files.first;
                                    final bytes = await file.readAsBytes();
                                    final fname = file.name;
                                    if (bytes.isNotEmpty) {
                                      setDialogState(() {
                                        localImageBytes = bytes;
                                        uploadedFileName = fname;
                                        isUploading = true;
                                      });
                                      try {
                                        final uploadRes = await apiService.uploadBanner(bytes, fname);
                                        final url = uploadRes['url'];
                                        setDialogState(() {
                                          imageCtrl.text = url;
                                          isUploading = false;
                                        });
                                      } catch (_) {
                                        setDialogState(() => isUploading = false);
                                      }
                                    }
                                  }
                                },
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<PosterSample>(
                          initialValue: selectedSample,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            helperText: 'Or pick a stock sample template',
                          ),
                          items: kPosterSamples.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                          onChanged: (s) {
                            if (s != null) {
                              setDialogState(() {
                                selectedSample = s;
                                if (s.title.isNotEmpty) {
                                  titleCtrl.text = s.title;
                                  descCtrl.text = s.desc;
                                  imageCtrl.text = s.imageUrl;
                                  localImageBytes = null;
                                  uploadedFileName = null;
                                }
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: imageCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Poster Image URL',
                            border: OutlineInputBorder(),
                            helperText: 'Filled automatically on file upload or stock selection',
                          ),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 14),
                        const Text('3. Ad Copy & Destination', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Creative Reference Name', border: OutlineInputBorder()),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(labelText: 'Ad Headline / Title', border: OutlineInputBorder()),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(labelText: 'Ad Description / Call to Action', border: OutlineInputBorder()),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: linkCtrl,
                          decoration: const InputDecoration(labelText: 'Destination / Landing URL', border: OutlineInputBorder()),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: widthCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Width (px)', border: OutlineInputBorder()),
                                onChanged: (_) => setDialogState(() {}),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: heightCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Height (px)', border: OutlineInputBorder()),
                                onChanged: (_) => setDialogState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedFormat,
                          decoration: const InputDecoration(labelText: 'Format', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: 'BANNER', child: Text('BANNER (Display & Poster)')),
                            DropdownMenuItem(value: 'NATIVE', child: Text('NATIVE (Content ad)')),
                            DropdownMenuItem(value: 'INTERSTITIAL', child: Text('INTERSTITIAL (Full screen)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedFormat = val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 24),

                  // Right Column: Live Real-Time Banner Preview
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.remove_red_eye_outlined, size: 16, color: Color(0xFF2563EB)),
                            const SizedBox(width: 6),
                            const Text('Live Ad Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const Spacer(),
                            Text(
                              '${widthCtrl.text}x${heightCtrl.text}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Visual appearance as rendered on publisher websites:',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 12),
                        AdBannerLivePreviewWidget(
                          width: int.tryParse(widthCtrl.text) ?? 300,
                          height: int.tryParse(heightCtrl.text) ?? 250,
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          imageUrl: imageCtrl.text,
                          imageBytes: localImageBytes,
                          maxWidth: 380,
                          maxHeight: 380,
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 14, color: Color(0xFF475569)),
                                  SizedBox(width: 6),
                                  Text('Format Specifications', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (int.tryParse(widthCtrl.text) ?? 300) > (int.tryParse(heightCtrl.text) ?? 250) * 2.2
                                    ? '• Layout: Horizontal Banner (Desktop/Mobile Header/Footer)\n• Recommended: 728x90, 970x250, 320x50'
                                    : (int.tryParse(heightCtrl.text) ?? 250) > (int.tryParse(widthCtrl.text) ?? 300) * 1.8
                                        ? '• Layout: Vertical Skyscraper Poster (Side Tower)\n• Recommended: 300x600, 160x600'
                                        : '• Layout: Standard Rectangle / Square Block\n• Recommended: 300x250, 336x280, 250x250',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF475569), height: 1.4),
                              ),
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
        actions: [
          if (isEditing)
            TextButton.icon(
              icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
              label: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    title: const Text('Delete Creative Poster?'),
                    content: Text('Are you sure you want to delete "${existingCreative['name']}"?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        onPressed: () => Navigator.pop(dCtx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  final String crtId = existingCreative['id'] ?? existingCreative['creativeId'] ?? '';
                  await apiService.deleteCreative(crtId);
                  nav.pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Creative deleted successfully!'), backgroundColor: Colors.red),
                    );
                  }
                  if (onCreated != null) onCreated();
                }
              },
            ),
          const Spacer(),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            icon: Icon(isEditing ? Icons.save_outlined : Icons.publish_rounded, size: 16),
            label: Text(isEditing ? 'Save Changes' : 'Publish Creative Poster'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final width = int.tryParse(widthCtrl.text) ?? 300;
              final height = int.tryParse(heightCtrl.text) ?? 250;
              if (isEditing) {
                final String crtId = existingCreative['id'] ?? existingCreative['creativeId'] ?? '';
                await apiService.updateCreative(
                  creativeId: crtId,
                  name: nameCtrl.text,
                  format: selectedFormat,
                  width: width,
                  height: height,
                  title: titleCtrl.text,
                  desc: descCtrl.text,
                  imageUrl: imageCtrl.text,
                  landingUrl: linkCtrl.text,
                  status: selectedStatus,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Creative poster updated successfully!'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                }
              } else {
                await apiService.createCreative(
                  campaignId,
                  nameCtrl.text,
                  selectedFormat,
                  width,
                  height,
                  titleCtrl.text,
                  descCtrl.text,
                  imageCtrl.text,
                  linkCtrl.text,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Creative poster published successfully!'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                }
              }
              nav.pop();
              if (onCreated != null) onCreated();
            },
          ),
        ],
      ),
    ),
  );
}
