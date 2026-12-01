import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminTaxonomyView extends StatefulWidget {
  const AdminTaxonomyView({super.key});

  @override
  State<AdminTaxonomyView> createState() => _AdminTaxonomyViewState();
}

class _AdminTaxonomyViewState extends State<AdminTaxonomyView> {
  List<dynamic> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _categories = await apiService.getCategories();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
        onPressed: () => _showAddDialog(),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _categories.length,
              itemBuilder: (context, idx) {
                final cat = _categories[idx];
                final isProhibited = cat['prohibited'] ?? cat['isProhibited'] ?? false;
                return Card(
                  child: ListTile(
                    leading: Icon(isProhibited ? Icons.not_interested : Icons.folder_open, color: isProhibited ? Colors.red : Colors.blue),
                    title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(cat['description'] ?? ''),
                    trailing: Chip(
                      label: Text(isProhibited ? 'Prohibited' : 'Allowed'),
                      backgroundColor: isProhibited ? Colors.red.shade50 : Colors.green.shade50,
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Category Name')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              await apiService.createCategory(nameCtrl.text, descCtrl.text, false);
              nav.pop();
              _load();
            },
            child: const Text('Save Category'),
          ),
        ],
      ),
    );
  }
}
