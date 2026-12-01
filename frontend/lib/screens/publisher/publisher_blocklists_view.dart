import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class PublisherBlocklistsView extends StatefulWidget {
  const PublisherBlocklistsView({super.key});

  @override
  State<PublisherBlocklistsView> createState() => _PublisherBlocklistsViewState();
}

class _PublisherBlocklistsViewState extends State<PublisherBlocklistsView> {
  List<dynamic> _blocklists = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _blocklists = await apiService.getBlocklists();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Block Category / Domain'),
        onPressed: () => _showAddDialog(),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _blocklists.isEmpty
              ? const Center(child: Text('No advertiser categories or domains blocked.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _blocklists.length,
                  itemBuilder: (context, idx) {
                    final b = _blocklists[idx];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.block, color: Colors.red),
                        title: Text(b['blockedCategory'] != null && b['blockedCategory'] != ''
                            ? 'Category: ${b['blockedCategory']}'
                            : 'Domain: ${b['blockedDomain']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await apiService.removeBlocklist(b['id']);
                            _load();
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showAddDialog() {
    final catCtrl = TextEditingController();
    final domainCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Blocklist Rule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Block Category (e.g. Gaming, Tobacco)')),
            TextField(controller: domainCtrl, decoration: const InputDecoration(labelText: 'Or Block Competitor Domain (e.g. competitor.com)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              await apiService.addBlocklist(catCtrl.text, domainCtrl.text);
              nav.pop();
              _load();
            },
            child: const Text('Save Rule'),
          ),
        ],
      ),
    );
  }
}
