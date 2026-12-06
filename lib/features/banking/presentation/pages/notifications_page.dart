import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';

/// `APP-15` — Categorized In-App Notifications Center.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final items = widget.controller.notifications;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CpHeader(
                    title: 'Notifications',
                    onBack: () {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      context.pop();
                    },
                    trailing: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const Key('notifications_mark_all_read'),
                        onTap: () {
                          widget.controller.markAllNotificationsRead();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content:
                                    Text('All notifications marked as read'),
                                duration: Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                        child: const Center(
                          child: CpIcon(
                            CpIconName.check,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notifications Card (`9:1270`)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: items.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: const BoxDecoration(
                                    color: AppColors.canvas,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const CpIcon(
                                    CpIconName.bell,
                                    size: 24,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No notifications yet',
                                  style: AppTypography.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Account alerts, transfer receipts, and verification updates will appear here.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.captionMedium,
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              for (int i = 0; i < items.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                _NotificationRow(
                                  item: items[i],
                                  onTap: () => widget.controller
                                      .markNotificationRead(items[i].id),
                                ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.onTap,
  });

  final AppNotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, CpIconName icon) = switch (item.category) {
      NotificationCategory.credit => (
          AppColors.successBg,
          AppColors.success,
          CpIconName.arrowDown,
        ),
      NotificationCategory.security => (
          AppColors.infoBg,
          AppColors.info,
          CpIconName.shield,
        ),
      NotificationCategory.cashback => (
          AppColors.warmPeachTint,
          AppColors.primaryOrange,
          CpIconName.star,
        ),
      NotificationCategory.verification => (
          AppColors.successBg,
          AppColors.success,
          CpIconName.check,
        ),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CpIcon(icon, size: 20, color: fg),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: AppTypography.labelMedium),
                  const SizedBox(height: 2),
                  Text(item.body, style: AppTypography.captionMedium),
                  const SizedBox(height: 4),
                  Text(
                    item.timeAgo,
                    style: AppTypography.captionMedium.copyWith(
                      color: const Color(0xFF9A9DB3),
                    ),
                  ),
                ],
              ),
            ),
            if (item.isUnread) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: AppColors.primaryOrange,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
