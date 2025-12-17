import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/theme.dart';
import '../../features/notification/presentation/notification_view_model.dart';
import '../../utils/notification_service.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  NotificationViewModel? _notificationViewModel;

  @override
  void initState() {
    super.initState();
    final notificationService = NotificationService(FirebaseFirestore.instance);
    _notificationViewModel = NotificationViewModel(notificationService, 'admin');
    _notificationViewModel!.startListeningToAdminNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Notifications', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _notificationViewModel != null
          ? ChangeNotifierProvider<NotificationViewModel>.value(
              value: _notificationViewModel!,
              child: Consumer<NotificationViewModel>(
                builder: (context, vm, _) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Recent Notifications
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Notifications',
                                    style: AppTheme.headline3,
                                  ),
                                  if (vm.adminNotifications.isNotEmpty)
                                    TextButton(
                                      onPressed: () async {
                                        // Mark all admin notifications as read
                                        for (final notification in vm.adminNotifications.where((n) => !n.read)) {
                                          await vm.markAdminNotificationAsRead(notification.id);
                                        }
                                      },
                                      child: Text(
                                        'Mark All Read',
                                        style: TextStyle(color: AppTheme.primaryColor),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (vm.adminNotifications.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 32),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.notifications_off_outlined,
                                          size: 64,
                                          color: AppTheme.primaryColor.withOpacity(0.3),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No admin notifications yet',
                                          style: AppTheme.bodyText1.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...vm.adminNotifications.map((notification) {
                                  final n = notification;
                                  return _buildNotificationItem(
                                    n.title,
                                    n.message,
                                    n.createdAt,
                                    n.read,
                                    n.id,
                                    vm,
                                  );
                                }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 64,
                      color: AppTheme.primaryColor.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No notifications available.',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNotificationItem(
    String title,
    String message,
    DateTime time,
    bool isRead,
    String notificationId,
    NotificationViewModel viewModel,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      color: isRead ? Colors.white : AppTheme.primaryColor.withOpacity(0.05),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getNotificationIcon(title),
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          title,
          style: AppTheme.bodyText1.copyWith(
            fontWeight: isRead ? FontWeight.normal : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: AppTheme.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(time),
              style: AppTheme.caption.copyWith(fontSize: 10),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.grey),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Notification'),
                    content: const Text('Are you sure you want to delete this notification?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('No')),
                      TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Yes', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );

                if (confirm == true) {
                  await viewModel.deleteAdminNotification(notificationId);
                }
              },
            ),
          ],
        ),
        onTap: () async {
          if (!isRead) {
            await viewModel.markAdminNotificationAsRead(notificationId);
          }
        },
      ),
    );
  }

  IconData _getNotificationIcon(String title) {
    if (title.contains('New Booking') || title.contains('Appointment')) return Icons.calendar_today;
    if (title.contains('Cancellation') || title.contains('Cancelled')) return Icons.cancel_outlined;
    if (title.contains('Reschedule')) return Icons.schedule;
    if (title.contains('Confirmed')) return Icons.check_circle_outline;
    return Icons.notifications;
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${(difference.inDays / 7).round()}w ago';
  }
}