import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';
import '../../models/models.dart';
import '../../widgets/publisher/ad_placement_preview_dialog.dart';
import '../../widgets/publisher/placement_code_dialog.dart';

class PublisherPlacementsView extends StatefulWidget {
  const PublisherPlacementsView({super.key});

  @override
  State<PublisherPlacementsView> createState() => _PublisherPlacementsViewState();
}

class _PublisherPlacementsViewState extends State<PublisherPlacementsView> {
  List<PropertyModel> _properties = [];
  List<PlacementModel> _placements = [];
  String? _selectedPropId;
  String? _publisherApiToken;
  bool _tokenVisible = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rawProps = await apiService.getProperties();
      _properties = rawProps.map((p) => PropertyModel.fromJson(p)).toList();
      final rawPlcs = await apiService.getPlacements(_selectedPropId);
      _placements = rawPlcs.map((p) => PlacementModel.fromJson(p)).toList();
      final tokenData = await apiService.getPublisherApiToken();
      _publisherApiToken = tokenData['apiToken']?.toString();
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _regenerateToken() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.amber),
            SizedBox(width: 8),
            Text('Regenerate API Token?'),
          ],
        ),
        content: const Text(
          'Regenerating your unique Publisher API Token will immediately revoke your existing token. '
          'Any websites, apps, or tags currently using the old token must be updated with the new token to continue serving live ads.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Regenerate Token'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final res = await apiService.regeneratePublisherApiToken();
      if (mounted && res['apiToken'] != null) {
        setState(() => _publisherApiToken = res['apiToken']?.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Publisher API Token regenerated successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to regenerate token: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Placement Slot'),
        onPressed: () => _showAddPlacementDialog(),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Explanatory Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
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
                            child: const Icon(Icons.ad_units_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ad Units & Placement Slots',
                                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Ad Units are designated ad slots embedded into your websites or mobile apps.',
                                  style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Each ad unit defines its exact dimensions (e.g. 728x90 Leaderboard, 300x250 Rectangle), assigned digital property, and minimum Floor CPM. Advertisers compete in real-time first-price auctions to fill each impression.',
                        style: TextStyle(color: Color(0xFFE0E7FF), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Unique Publisher API Token Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE0E7FF), width: 1.5),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF8FAFC), Color(0xFFEEF2FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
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
                                    color: const Color(0xFF4F46E5).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.key_rounded, color: Color(0xFF4F46E5), size: 22),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Unique Publisher API Token',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                    ),
                                    Text(
                                      'Authenticates your digital properties, live auction tags, and ad requests',
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.refresh_rounded, size: 14),
                              label: const Text('Regenerate Token'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF4F46E5),
                                side: const BorderSide(color: Color(0xFFC7D2FE)),
                              ),
                              onPressed: _regenerateToken,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.shield_outlined, size: 18, color: Color(0xFF10B981)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _publisherApiToken == null
                                      ? 'Loading API Token...'
                                      : (_tokenVisible
                                          ? _publisherApiToken!
                                          : (_publisherApiToken!.length > 12
                                              ? '${_publisherApiToken!.substring(0, 10)}••••••••••••••••${_publisherApiToken!.substring(_publisherApiToken!.length - 4)}'
                                              : _publisherApiToken!)),
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(_tokenVisible ? Icons.visibility_off : Icons.visibility, size: 18),
                                tooltip: _tokenVisible ? 'Hide Token' : 'Reveal Token',
                                onPressed: () => setState(() => _tokenVisible = !_tokenVisible),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF4F46E5)),
                                tooltip: 'Copy API Token',
                                onPressed: _publisherApiToken == null
                                    ? null
                                    : () {
                                        Clipboard.setData(ClipboardData(text: _publisherApiToken!));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Publisher API Token copied to clipboard!'),
                                            backgroundColor: Color(0xFF4F46E5),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.info_outline, size: 13, color: Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Pass this token as data-vistara-token in HTML tags, or X-Publisher-Token HTTP header for direct REST integration.',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Filter & Actions Bar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list, color: Color(0xFF4F46E5), size: 20),
                        const SizedBox(width: 8),
                        const Text('Filter by Property: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<String?>(
                            isExpanded: true,
                            value: _selectedPropId,
                            underline: const SizedBox(),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text('All Properties (${_placements.length} total units)'),
                              ),
                              ..._properties.map<DropdownMenuItem<String?>>((p) {
                                return DropdownMenuItem<String?>(
                                  value: p.id,
                                  child: Text('${p.name} (${p.domainOrBundle})'),
                                );
                              }),
                            ],
                            onChanged: (val) async {
                              setState(() => _selectedPropId = val);
                              final rawPlcs = await apiService.getPlacements(val);
                              setState(() => _placements = rawPlcs.map((p) => PlacementModel.fromJson(p)).toList());
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('New Placement Slot'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _showAddPlacementDialog(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (_placements.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.layers_clear, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No ad placement slots created yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                            'Create your first ad placement slot (e.g. 728x90 Leaderboard or 300x250 Medium Rectangle) to generate embed snippets.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Create First Ad Placement'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), foregroundColor: Colors.white),
                            onPressed: () => _showAddPlacementDialog(),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._placements.map((plc) {
                    final prop = _properties.where((p) => p.id == plc.propertyId).firstOrNull;
                    final floor = plc.floorCpmRupees.toStringAsFixed(2);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF2FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.ad_units, color: Color(0xFF4F46E5), size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plc.name,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            prop != null && prop.isMobileApp ? Icons.phone_android : Icons.language,
                                            size: 14,
                                            color: const Color(0xFF64748B),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            prop != null ? '${prop.name} (${prop.domainOrBundle})' : 'Property ID: ${plc.propertyId}',
                                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${plc.width} x ${plc.height} • ${plc.format}',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Floor: ₹$floor CPM',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            const SizedBox(height: 14),
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Slot ID: ${plc.id}',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'monospace'),
                                ),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      icon: const Icon(Icons.copy, size: 14),
                                      label: const Text('Copy Snippet'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF2563EB),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                      onPressed: () async {
                                        final code = await apiService.getPlacementCode(plc.id);
                                        final snippet = code['directHtmlSnippet'] ?? code['jsTagSnippet'] ?? '';
                                        Clipboard.setData(ClipboardData(text: snippet));
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Placement embed snippet copied to clipboard!'),
                                              backgroundColor: Color(0xFF10B981),
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton.icon(
                                      icon: const Icon(Icons.code, size: 14),
                                      label: const Text('All Code & SDKs'),
                                      onPressed: () => _showCodeDialog(plc),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton.icon(
                                      icon: const Icon(Icons.visibility, size: 14),
                                      label: const Text('Live Ad Preview'),
                                      onPressed: () => _showPreviewDialog(plc, prop),
                                    ),
                                  ],
                                ),
                              ],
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

  void _showAddPlacementDialog() {
    if (_properties.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('No Properties Found'),
          content: const Text('You must register at least one Website or Mobile App property before creating ad placement slots.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        ),
      );
      return;
    }

    String selectedProp = _selectedPropId ?? _properties.first.id;
    PlacementPreset selectedPreset = kPlacementPresets.first;
    final nameCtrl = TextEditingController(text: selectedPreset.defaultName);
    final widthCtrl = TextEditingController(text: selectedPreset.width.toString());
    final heightCtrl = TextEditingController(text: selectedPreset.height.toString());
    final floorCtrl = TextEditingController(text: '10.0');
    String selectedFormat = selectedPreset.format;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.ad_units, color: Color(0xFF4F46E5)),
              SizedBox(width: 8),
              Text('Create Ad Placement Slot', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Target Property', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedProp,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    items: _properties.map<DropdownMenuItem<String>>((p) {
                      return DropdownMenuItem(value: p.id, child: Text('${p.name} (${p.domainOrBundle})'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedProp = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Select Standard IAB Size Preset', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<PlacementPreset>(
                    initialValue: selectedPreset,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    items: kPlacementPresets.map((p) => DropdownMenuItem(value: p, child: Text(p.label))).toList(),
                    onChanged: (p) {
                      if (p != null) {
                        setDialogState(() {
                          selectedPreset = p;
                          if (p.width > 0) {
                            nameCtrl.text = p.defaultName;
                            widthCtrl.text = p.width.toString();
                            heightCtrl.text = p.height.toString();
                          }
                          selectedFormat = p.format;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Placement Slot Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: widthCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Width (px)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Height (px)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedFormat,
                    decoration: const InputDecoration(labelText: 'Format', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'BANNER', child: Text('BANNER (Display & Poster)')),
                      DropdownMenuItem(value: 'INTERSTITIAL', child: Text('INTERSTITIAL (Full screen)')),
                      DropdownMenuItem(value: 'NATIVE', child: Text('NATIVE (Custom styled)')),
                      DropdownMenuItem(value: 'REWARDED', child: Text('REWARDED (Video / Gamified)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedFormat = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: floorCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Floor Price CPM (INR) - Min winning bid',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), foregroundColor: Colors.white),
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final width = int.tryParse(widthCtrl.text) ?? 300;
                final height = int.tryParse(heightCtrl.text) ?? 250;
                final floorMicros = ((double.tryParse(floorCtrl.text) ?? 10.0) * 1000000).toInt();
                await apiService.createPlacement(selectedProp, nameCtrl.text, selectedFormat, width, height, floorMicros);
                nav.pop();
                final rawPlcs = await apiService.getPlacements(_selectedPropId);
                setState(() => _placements = rawPlcs.map((p) => PlacementModel.fromJson(p)).toList());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Placement slot "${nameCtrl.text}" created successfully!'),
                      backgroundColor: const Color(0xFF10B981),
                    ),
                  );
                }
              },
              child: const Text('Create Placement Slot'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPreviewDialog(PlacementModel plc, PropertyModel? prop) {
    showDialog(
      context: context,
      builder: (ctx) => AdPlacementPreviewDialog(placement: plc.toJson(), property: prop?.toJson()),
    );
  }

  void _showCodeDialog(PlacementModel plc) async {
    final code = await apiService.getPlacementCode(plc.id);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => PlacementCodeDialog(placement: plc.toJson(), code: code),
    );
  }
}
