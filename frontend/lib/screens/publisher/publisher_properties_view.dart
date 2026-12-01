import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';
import '../../models/models.dart';
import '../../widgets/publisher/placement_code_dialog.dart';

class PublisherPropertiesView extends StatefulWidget {
  const PublisherPropertiesView({super.key});

  @override
  State<PublisherPropertiesView> createState() => _PublisherPropertiesViewState();
}

class _PublisherPropertiesViewState extends State<PublisherPropertiesView> {
  List<PropertyModel> _properties = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final raw = await apiService.getProperties();
      _properties = raw.map((p) => PropertyModel.fromJson(p)).toList();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final verifiedCount = _properties.where((p) => p.isVerified).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Property'),
        onPressed: () => _showAddDialog(),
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
                      colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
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
                            child: const Icon(Icons.domain_verification_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Digital Properties & Ad Inventory',
                                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'A Property is any digital medium you own (Website, Blog, or Mobile App) where ads will be served.',
                                  style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Why Verify? Advertisers and programmatic DSPs require verified domain ownership and ads.txt compliance to bid top CPM rates. Once verified, you can attach ad placements (Banners, Interstitials, Native units) to start earning revenue.',
                        style: TextStyle(color: Color(0xFFE0E7FF), fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildHeaderStatChip('Total Properties', '${_properties.length}', Icons.language),
                          _buildHeaderStatChip('Verified & Active', '$verifiedCount', Icons.check_circle_outline),
                          _buildHeaderStatChip('ads.txt Protection', 'IAB Direct Compliant', Icons.security),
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
                      'Registered Properties (${_properties.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Website or App'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showAddDialog(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_properties.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.web_asset_off, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No digital properties registered yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                            'Add your website, blog, or mobile application to begin monetizing your traffic with Vistara Ads.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Register Your First Property'),
                            onPressed: () => _showAddDialog(),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._properties.map((p) => _buildPropertyCard(p)),
              ],
            ),
    );
  }

  Widget _buildHeaderStatChip(String label, String value, IconData icon) {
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
            style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 11),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(PropertyModel p) {
    final isVerified = p.isVerified;
    final isWebsite = p.isWebsite;
    final adsTxtLine = p.adsTxtEntry(apiService.publisherId ?? (p.publisherId.isNotEmpty ? p.publisherId : 'pub_demo_001'));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isVerified ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isWebsite ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isWebsite ? Icons.language : Icons.phone_android,
                    color: isWebsite ? const Color(0xFF2563EB) : const Color(0xFF16A34A),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              p.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isWebsite ? 'WEBSITE' : 'MOBILE APP',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        p.domainOrBundle,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isVerified ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isVerified ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVerified ? Icons.check_circle : Icons.pending,
                        size: 14,
                        color: isVerified ? const Color(0xFF15803D) : const Color(0xFFB45309),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isVerified ? 'VERIFIED & ACTIVE' : 'PENDING VERIFICATION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isVerified ? const Color(0xFF15803D) : const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),

            // Ownership Verification & ads.txt Box
            Container(
              padding: const EdgeInsets.all(14),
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
                        'Ownership Verification & ads.txt Authorization',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                      ),
                      Text(
                        'Property ID: ${p.id}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Complete any of these 3 standard steps to prove ownership or authorize ad serving on your domain:',
                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 10),

                  // Option A: DNS TXT
                  _buildCopyRow(
                    label: 'DNS TXT Record (Host: @ or ${p.domainOrBundle})',
                    codeSnippet: p.dnsTxtRecord,
                    tooltip: 'Add this TXT record in your domain registrar (GoDaddy, Cloudflare, Namecheap)',
                  ),
                  const SizedBox(height: 6),

                  // Option B: HTML Meta Tag
                  _buildCopyRow(
                    label: 'HTML <meta> Tag (Paste inside <head> of your site)',
                    codeSnippet: p.htmlMetaTag,
                    tooltip: 'Paste into index.html or theme header',
                  ),
                  const SizedBox(height: 6),

                  // Option C: ads.txt
                  _buildCopyRow(
                    label: 'ads.txt Entry (Create /ads.txt file on your website root)',
                    codeSnippet: adsTxtLine,
                    tooltip: 'Standard IAB ads.txt line to authorize programmatic buyers',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Actions Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (!isVerified)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.verified, size: 16),
                        label: const Text('Verify Ownership Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          await apiService.verifyProperty(p.id);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Property "${p.name}" verified successfully! Ad serving is now active.'),
                                backgroundColor: const Color(0xFF10B981),
                              ),
                            );
                            _load();
                          }
                        },
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, size: 16, color: Color(0xFF16A34A)),
                            SizedBox(width: 6),
                            Text('Domain Ownership Confirmed', style: TextStyle(fontSize: 12, color: Color(0xFF16A34A), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                  ],
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_circle_outline, size: 16),
                  label: const Text('Create Ad Unit for this Property'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _showAddPlacementForPropertyDialog(p),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyRow({required String label, required String codeSnippet, required String tooltip}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                const SizedBox(height: 2),
                SelectableText(
                  codeSnippet,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16, color: Color(0xFF2563EB)),
            tooltip: tooltip,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: codeSnippet));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Copied: $codeSnippet'),
                  backgroundColor: const Color(0xFF2563EB),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    final nameCtrl = TextEditingController();
    final domainCtrl = TextEditingController();
    String type = 'WEBSITE';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.add_business_rounded, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text('Register Website or App Property', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Register your digital property to start serving banner, native, or video ads.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Platform Type', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'WEBSITE', child: Text('Website / Web Application')),
                    DropdownMenuItem(value: 'MOBILE_APP', child: Text('Mobile Application (Android / iOS)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => type = val);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Property Name',
                    hintText: 'e.g. Daily Tech News Portal',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: domainCtrl,
                  decoration: InputDecoration(
                    labelText: type == 'WEBSITE' ? 'Domain or Subdomain' : 'App Package ID / Bundle ID',
                    hintText: type == 'WEBSITE' ? 'e.g. news.example.com' : 'e.g. com.example.newsapp',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
              onPressed: () async {
                if (nameCtrl.text.isNotEmpty && domainCtrl.text.isNotEmpty) {
                  final nav = Navigator.of(ctx);
                  await apiService.createProperty(nameCtrl.text, type, domainCtrl.text);
                  nav.pop();
                  _load();
                }
              },
              child: const Text('Save & Generate Verification'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPlacementForPropertyDialog(PropertyModel property) {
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
          title: Row(
            children: [
              const Icon(Icons.ad_units, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'New Ad Unit for ${property.name}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assigning ad placement slot directly to ${property.domainOrBundle}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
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
                    decoration: const InputDecoration(labelText: 'Ad Unit Name', border: OutlineInputBorder()),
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
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
              onPressed: () async {
                final nav = Navigator.of(ctx);
                final width = int.tryParse(widthCtrl.text) ?? 300;
                final height = int.tryParse(heightCtrl.text) ?? 250;
                final floorMicros = ((double.tryParse(floorCtrl.text) ?? 10.0) * 1000000).toInt();
                await apiService.createPlacement(property.id, nameCtrl.text, selectedFormat, width, height, floorMicros);
                nav.pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Ad unit "${nameCtrl.text}" created successfully for ${property.name}!'),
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
}
