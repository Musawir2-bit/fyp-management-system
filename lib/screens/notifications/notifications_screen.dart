import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../models/enums.dart';
import '../../models/notification_model.dart';
import '../../providers/providers.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common/empty_state.dart';

/// In-app notifications list.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in required')));

    final stream = ref.watch(notificationRepositoryProvider).watchUserNotifications(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationRepositoryProvider).markAllAsRead(user.id),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyStateWidget(
              title: 'All caught up',
              message: 'You have no notifications.',
              icon: Icons.notifications_none,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final n = items[i];
              return ListTile(
                tileColor: n.isRead ? null : AppColors.indigo.withValues(alpha: 0.06),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: CircleAvatar(
                  backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
                  child: Icon(_iconFor(n.type), color: AppColors.indigo, size: 20),
                ),
                title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.w600)),
                subtitle: Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Text(AppDateUtils.timeAgo(n.createdAt), style: TextStyle(fontSize: 11, color: AppColors.slate)),
                onTap: () => ref.read(notificationRepositoryProvider).markAsRead(n.id),
              );
            },
          );
        },
      ),
    );
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.feedback:
        return Icons.comment;
      case NotificationType.deadline:
        return Icons.event;
      case NotificationType.approval:
        return Icons.check_circle_outline;
      case NotificationType.progress:
        return Icons.timeline;
      case NotificationType.system:
        return Icons.notifications;
    }
  }
}
