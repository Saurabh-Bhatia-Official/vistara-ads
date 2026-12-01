import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class NotificationBellButton extends StatefulWidget {
  const NotificationBellButton({super.key});

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchCount();
  }

  Future<void> _fetchCount() async {
    final count = await apiService.getUnreadNotificationCount();
    if (mounted) setState(() => _unreadCount = count);
  }

  void _showNotificationsDialog() async {
    final notifs = await apiService.getNotifications();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications_active, color: Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Notifications & Alerts'),
          ],
        ),
        content: SizedBox(
          width: 480,
          height: 380,
          child: notifs.isEmpty
              ? const Center(child: Text('No notifications yet.'))
              : ListView.builder(
                  itemCount: notifs.length,
                  itemBuilder: (context, idx) {
                    final n = notifs[idx];
                    final isRead = n['read'] ?? n['isRead'] ?? false;
                    return Card(
                      color: isRead ? Colors.white : const Color(0xFFEFF6FF),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          n['type'] == 'ALERT'
                              ? Icons.warning_amber_rounded
                              : (n['type'] == 'SUCCESS' ? Icons.check_circle_outline : Icons.info_outline),
                          color: n['type'] == 'ALERT' ? Colors.red : Colors.blue,
                        ),
                        title: Text(n['title'] ?? 'Notice', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text(n['message'] ?? '', style: const TextStyle(fontSize: 12)),
                        trailing: !isRead
                            ? IconButton(
                                icon: const Icon(Icons.mark_email_read_outlined, size: 18),
                                tooltip: 'Mark as read',
                                onPressed: () async {
                                  await apiService.markNotificationAsRead(n['id']);
                                  _fetchCount();
                                  if (ctx.mounted) {
                                    Navigator.pop(ctx);
                                    _showNotificationsDialog();
                                  }
                                },
                              )
                            : null,
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'Notifications',
          onPressed: _showNotificationsDialog,
        ),
        if (_unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$_unreadCount',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
