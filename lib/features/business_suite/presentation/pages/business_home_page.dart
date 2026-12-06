import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_bottom_tab_bar.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../controllers/business_suite_controller.dart';

/// `BIZ-01` — Business Suite Home (`Okafor Ventures Ltd`).
class BusinessHomePage extends StatefulWidget {
  const BusinessHomePage({
    super.key,
    required this.controller,
  });

  final BusinessSuiteController controller;

  @override
  State<BusinessHomePage> createState() => _BusinessHomePageState();
}

class _BusinessHomePageState extends State<BusinessHomePage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  void _openWorkspaceSwitcher() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Switch account',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.brandNavy,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.brandNavy,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        widget.controller.initials,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: AppColors.surface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    widget.controller.businessName.isNotEmpty
                        ? widget.controller.businessName
                        : 'Business Account',
                    style: AppTypography.labelMedium,
                  ),
                  subtitle: Text(
                    widget.controller.accountNumber.isNotEmpty
                        ? 'Business · ${widget.controller.accountNumber}'
                        : 'Business account',
                    style: AppTypography.captionMedium,
                  ),
                  trailing: const CpIcon(
                    CpIconName.check,
                    size: 18,
                    color: AppColors.success,
                  ),
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  key: const Key('switcher_personal_account'),
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.warmPeachTint,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        'CP',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ),
                  title: const Text(
                    'Personal account',
                    style: AppTypography.labelMedium,
                  ),
                  subtitle: const Text(
                    'Switch to personal banking',
                    style: AppTypography.captionMedium,
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(AppRoutes.appHome);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _copyPaymentLink() {
    final slug = widget.controller.businessName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final link = 'https://pay.centerpoint.ng/${slug.isEmpty ? 'business' : slug}';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Payment link copied: $link'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          bottomNavigationBar: CpBottomTabBar(
            currentIndex: 0,
            onTap: (index) {
              switch (index) {
                case 0:
                  return;
                case 1:
                  context.push(AppRoutes.bizBulkTransfer);
                case 2:
                  context.push(AppRoutes.bizStatements);
                case 3:
                  context.push(AppRoutes.bizApprovals);
                case 4:
                  context.push(AppRoutes.bizTeamRoles);
              }
            },
          ),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header (`10:1045`)
                  Row(
                    children: [
                      GestureDetector(
                        key: const Key('biz_account_switcher'),
                        onTap: _openWorkspaceSwitcher,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.brandNavy,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              c.initials,
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: _openWorkspaceSwitcher,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Business account',
                                style: AppTypography.captionMedium,
                              ),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      c.businessName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.titleLarge,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const CpIcon(
                                    CpIconName.chevronDown,
                                    size: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: AppColors.surface,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push(AppRoutes.notifications),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: CpIcon(
                                CpIconName.bell,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Business Balance Card (`10:1053`)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.brandNavy,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Business balance',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textOnDarkSubtle,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            c.formattedBalance,
                            key: const Key('biz_balance_text'),
                            style: AppTypography.displayMedium.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${c.accountNumber} · ${c.bankShortName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.textOnDarkSubtle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            CpStatusPill(
                              status: CpBadgeStatus.success,
                              label: c.statusLabel,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4 Quick Actions (`10:1080`)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BizQuickAction(
                          key: const Key('biz_qa_send'),
                          icon: CpIconName.transfer,
                          label: 'Send',
                          onTap: () => context.push(AppRoutes.sendRecipient),
                        ),
                        _BizQuickAction(
                          key: const Key('biz_qa_bulk'),
                          icon: CpIconName.users,
                          label: 'Bulk pay',
                          onTap: () => context.push(AppRoutes.bizBulkTransfer),
                        ),
                        _BizQuickAction(
                          key: const Key('biz_qa_paylink'),
                          icon: CpIconName.link,
                          label: 'Pay link',
                          onTap: _copyPaymentLink,
                        ),
                        _BizQuickAction(
                          key: const Key('biz_qa_approvals'),
                          icon: CpIconName.check,
                          label: 'Approvals',
                          badgeCount: c.pendingApprovalsCount,
                          onTap: () => context.push(AppRoutes.bizApprovals),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Collections This Week Bar Chart Card (`10:1110`)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Collections this week',
                                    style: AppTypography.captionMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    c.formattedWeeklyCollections,
                                    style: AppTypography.keypadDigit.copyWith(
                                      color: AppColors.brandNavy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CpStatusPill(
                              status: CpBadgeStatus.success,
                              label: c.weeklyGrowthLabel,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 122,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 0; i < c.weeklyBars.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: (c.weeklyBars[i].relativeHeight *
                                                96)
                                            .clamp(16, 96),
                                        decoration: BoxDecoration(
                                          color: c.weeklyBars[i].isHighlight
                                              ? AppColors.primaryOrange
                                              : AppColors.warmPeachTint,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        c.weeklyBars[i].dayLabel,
                                        style: AppTypography.captionMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Recent Business Activity Card (`10:1118`)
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
                    child: c.recentActivities.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: AppColors.canvas,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const CpIcon(
                                    CpIconName.receipt,
                                    size: 22,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No transactions yet',
                                  style: AppTypography.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Incoming business collections and payouts will appear here.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.captionMedium,
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              for (int i = 0;
                                  i < c.recentActivities.length;
                                  i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppColors.border),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Color(
                                      c.recentActivities[i].avatarBgHex,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      c.recentActivities[i].initials,
                                      style: AppTypography.labelMedium.copyWith(
                                        color: Color(
                                          c.recentActivities[i].avatarTextHex,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.recentActivities[i].title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.labelMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.recentActivities[i].subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.captionMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  c.recentActivities[i].amountFormatted,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Workspace Links (Team & Statements)
                  Row(
                    children: [
                      Expanded(
                        child: _BizShortcutChip(
                          key: const Key('biz_link_team'),
                          icon: CpIconName.users,
                          label: 'Team (${c.teamMembers.length})',
                          onTap: () => context.push(AppRoutes.bizTeamRoles),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BizShortcutChip(
                          key: const Key('biz_link_statements'),
                          icon: CpIconName.file,
                          label: 'Statements',
                          onTap: () => context.push(AppRoutes.bizStatements),
                        ),
                      ),
                    ],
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

class _BizQuickAction extends StatelessWidget {
  const _BizQuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final CpIconName icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.warmPeachTint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: CpIcon(
                      icon,
                      size: 24,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTypography.captionMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BizShortcutChip extends StatelessWidget {
  const _BizShortcutChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final CpIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CpIcon(icon, size: 18, color: AppColors.brandNavy),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium,
                ),
              ),
              const CpIcon(
                CpIconName.chevron,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
