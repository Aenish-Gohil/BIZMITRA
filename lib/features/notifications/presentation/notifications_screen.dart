import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/notification_controller.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationControllerProvider);
    final notifications = notifState.notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Notifications', style: AppTypography.titleLarge),
        actions: [
          if (notifState.unreadCount > 0)
            TextButton(
              onPressed: () => ref.read(notificationControllerProvider.notifier).markAllAsRead(),
              child: const Text('Mark all as read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyState(
              title: 'No notifications',
              description: 'You are all caught up! New alerts and milestones will appear here.',
              icon: Icons.notifications_none_rounded,
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: AppCard(
                    onTap: () {
                      ref.read(notificationControllerProvider.notifier).markAsRead(notif.id);
                      if (notif.route != null) {
                        context.push(notif.route!);
                      }
                    },
                    padding: const EdgeInsets.all(14),
                    border: Border.all(
                      color: notif.isRead ? AppColors.border : AppColors.primaryLight,
                      width: notif.isRead ? 1 : 1.5,
                    ),
                    backgroundColor: notif.isRead ? AppColors.surface : AppColors.primarySoft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildNotifIcon(notif.type),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      notif.title,
                                      style: AppTypography.titleSmall.copyWith(
                                        fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (!notif.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notif.message,
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormatter.formatDisplayDate(notif.timestamp),
                                style: AppTypography.bodySmall.copyWith(fontSize: 10, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildNotifIcon(NotificationType type) {
    IconData icon;
    Color color;
    Color bg;

    switch (type) {
      case NotificationType.lowStock:
        icon = Icons.warning_amber_rounded;
        color = AppColors.warningDark;
        bg = AppColors.warningSoft;
        break;
      case NotificationType.paymentDue:
        icon = Icons.account_balance_wallet_outlined;
        color = AppColors.error;
        bg = AppColors.errorSoft;
        break;
      case NotificationType.saleMilestone:
        icon = Icons.emoji_events_rounded;
        color = AppColors.primary;
        bg = AppColors.primarySoft;
        break;
      case NotificationType.aiRecommendation:
        icon = Icons.auto_awesome;
        color = AppColors.aiGradientStart;
        bg = AppColors.secondaryLight;
        break;
      case NotificationType.system:
        icon = Icons.info_outline_rounded;
        color = AppColors.textSecondary;
        bg = AppColors.surfaceVariant;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
