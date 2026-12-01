import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class AdminUsersView extends StatefulWidget {
  const AdminUsersView({super.key});

  @override
  State<AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<AdminUsersView> {
  List<dynamic> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _users = await apiService.getAllUsers();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _users.length,
              itemBuilder: (context, idx) {
                final u = _users[idx];
                final isSuspended = u['status'] == 'SUSPENDED';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(u['fullName']?[0] ?? 'U')),
                    title: Text('${u['fullName']} (${u['email']})', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Role: ${u['role']} • Status: ${u['status']}'),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: isSuspended ? Colors.green : Colors.red.shade700),
                      onPressed: () async {
                        await apiService.toggleUserStatus(u['id'], !isSuspended);
                        _load();
                      },
                      child: Text(isSuspended ? 'Restore' : 'Suspend', style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
