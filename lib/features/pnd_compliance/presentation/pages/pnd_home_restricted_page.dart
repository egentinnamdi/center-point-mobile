import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_bottom_tab_bar.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_pnd_banner.dart';
import '../controllers/pnd_compliance_controller.dart';
import '../widgets/pnd_transfer_blocked_sheet.dart';

/// `PND-01 · Home — restricted` (`5:406`).
class PndHomeRestrictedPage extends StatefulWidget {
  const PndHomeRestrictedPage({super.key, required this.controller});

  final PndComplianceController controller;

  @override
  State<PndHomeRestrictedPage> createState() => _PndHomeRestrictedPageState();
}

class _PndHomeRestrictedPageState extends State<PndHomeRestrictedPage> {
  bool _redirectedOnApproval = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_syncStatus);
  }

  Future<void> _syncStatus() async {
    await widget.controller.refreshStatus();
    if (!mounted || _redirectedOnApproval) return;
    final snap = widget.controller.snapshot;
    if (!snap.pndActive || snap.reviewStatus == 'approved') {
      _redirectedOnApproval = true;
      context.go(AppRoutes.pndApproved);
    } else if (snap.reviewStatus == 'action_needed') {
      context.push(AppRoutes.pndActionNeeded);
    }
  }

  Future<void> _copyAccount(BuildContext context, String accountNumber) async {
    await Clipboard.setData(
      ClipboardData(text: accountNumber.replaceAll(' ', '')),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account number copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        bottomNavigationBar: CpBottomTabBar(
          currentIndex: 0,
          onTap: (index) {
            if (index == 0) return;
            if (index == 4) {
              context.push(AppRoutes.pndVerificationStatus);
              return;
            }
            showPndTransferBlockedSheet(context);
          },
        ),
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final data = controller.snapshot;
              return RefreshIndicator(
                color: AppColors.primaryOrange,
                onRefresh: _syncStatus,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.brandNavy,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            data.initials,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Good morning,',
                                style: AppTypography.captionMedium,
                              ),
                              Text(
                                data.accountHolderName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        _RoundTopAction(
                          icon: CpIconName.headset,
                          onTap: () => context.push(AppRoutes.supportChat),
                        ),
                        const SizedBox(width: 12),
                        _RoundTopAction(
                          icon: CpIconName.bell,
                          onTap: () =>
                              context.push(AppRoutes.pndVerificationStatus),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CpPndBanner(
                      onTap: () =>
                          context.push(AppRoutes.pndVerificationStatus),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.brandNavy,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned(
                            right: -46,
                            top: -50,
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.35),
                                  width: 18,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Available balance',
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.textOnDarkSubtle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: controller.toggleHideBalance,
                                      child: const CpIcon(
                                        CpIconName.eye,
                                        size: 16,
                                        color: AppColors.textOnDarkSubtle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  controller.hideBalance
                                      ? '••••••••'
                                      : data.balanceFormatted,
                                  style: AppTypography.displayMedium.copyWith(
                                    color: AppColors.surface,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${data.accountNumber} · ${data.bankName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.captionMedium
                                            .copyWith(
                                              color: AppColors.textOnDarkSubtle,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _copyAccount(
                                        context,
                                        data.accountNumber,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const CpIcon(
                                              CpIconName.copy,
                                              size: 14,
                                              color: AppColors.surface,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Copy',
                                              style: AppTypography.captionMedium
                                                  .copyWith(
                                                    color: AppColors.surface,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuickActionTile(
                            key: const Key('pnd_action_add_money'),
                            icon: CpIconName.plus,
                            label: 'Add money',
                            locked: false,
                            onTap: () => context.push(AppRoutes.addMoney),
                          ),
                          _QuickActionTile(
                            key: const Key('pnd_action_send'),
                            icon: CpIconName.transfer,
                            label: 'Send',
                            locked: true,
                            onTap: () => showPndTransferBlockedSheet(context),
                          ),
                          _QuickActionTile(
                            key: const Key('pnd_action_airtime'),
                            icon: CpIconName.phone,
                            label: 'Airtime',
                            locked: true,
                            onTap: () => showPndTransferBlockedSheet(context),
                          ),
                          _QuickActionTile(
                            key: const Key('pnd_action_bills'),
                            icon: CpIconName.receipt,
                            label: 'Bills',
                            locked: true,
                            onTap: () => showPndTransferBlockedSheet(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Recent activity',
                            style: AppTypography.titleLarge,
                          ),
                        ),
                        Text(
                          'See all',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                      child: data.recentActivities.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                children: [
                                  const CpIcon(
                                    CpIconName.receipt,
                                    size: 24,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No transactions yet',
                                    style: AppTypography.labelMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Your account balance is ${data.balanceFormatted}. Pull down to check approval status.',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.captionMedium,
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                          for (int i = 0;
                              i < data.recentActivities.length;
                              i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: data.recentActivities[i].isCredit
                                          ? AppColors.successBg
                                          : AppColors.canvas,
                                      borderRadius: BorderRadius.circular(
                                        data.recentActivities[i].isCredit
                                            ? 20
                                            : 12,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: data.recentActivities[i].initials !=
                                            null
                                        ? Text(
                                            data.recentActivities[i].initials!,
                                            style: AppTypography.labelMedium
                                                .copyWith(
                                                  color: AppColors.success,
                                                ),
                                          )
                                        : const CpIcon(
                                            CpIconName.star,
                                            size: 20,
                                            color: AppColors.textPrimary,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.recentActivities[i].title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.labelMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          data.recentActivities[i].subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.captionMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (data.recentActivities[i].amountLabel !=
                                      null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      data.recentActivities[i].amountLabel!,
                                      style: AppTypography.labelMedium.copyWith(
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoundTopAction extends StatelessWidget {
  const _RoundTopAction({required this.icon, required this.onTap});
  final CpIconName icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: CpIcon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.locked,
    required this.onTap,
  });

  final CpIconName icon;
  final String label;
  final bool locked;
  final VoidCallback onTap;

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
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: locked
                        ? AppColors.borderSubtle
                        : AppColors.warmPeachTint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: CpIcon(
                    icon,
                    size: 24,
                    color: locked
                        ? AppColors.textSecondary
                        : AppColors.primaryOrange,
                  ),
                ),
                if (locked)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: AppColors.warningAccent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const CpIcon(
                        CpIconName.lock,
                        size: 12,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.captionMedium.copyWith(
                color: locked ? AppColors.textSecondary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
