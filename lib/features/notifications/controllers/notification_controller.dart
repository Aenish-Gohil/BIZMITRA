import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';

class NotificationState {
  final List<AppNotification> notifications;

  const NotificationState({this.notifications = const []});

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({List<AppNotification>? notifications}) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
    );
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController();
});

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController()
      : super(
          NotificationState(
            notifications: [
              AppNotification(
                id: 'notif_001',
                title: 'Out of Stock Alert',
                message: 'Aashirvaad Shudh Chakki Atta 5kg is currently out of stock.',
                timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
                type: NotificationType.lowStock,
                route: '/inventory',
              ),
              AppNotification(
                id: 'notif_002',
                title: 'High Customer Dues Pending',
                message: 'Rajesh Gupta has ₹3,500 pending dues overdue by 14 days.',
                timestamp: DateTime.now().subtract(const Duration(hours: 2)),
                type: NotificationType.paymentDue,
                route: '/customers',
              ),
              AppNotification(
                id: 'notif_003',
                title: 'Daily Sales Milestone Reached 🎉',
                message: 'Congratulations! Today\'s sales crossed ₹1,500.',
                timestamp: DateTime.now().subtract(const Duration(hours: 4)),
                type: NotificationType.saleMilestone,
                route: '/sales',
              ),
            ],
          ),
        );

  void markAsRead(String id) {
    final updated = state.notifications.map((n) {
      if (n.id == id) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);
  }

  void markAllAsRead() {
    final updated = state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);
  }

  void addNotification(AppNotification notification) {
    state = state.copyWith(
      notifications: [notification, ...state.notifications],
    );
  }
}
