import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../controllers/banking_controller.dart';
import '../widgets/transaction_row_tile.dart';

/// `APP-01` — Core Personal Banking Home (Tab 0 inside [MainBankingShellPage]).
class BankingHomePage extends StatefulWidget {
  const BankingHomePage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<BankingHomePage> createState() => _BankingHomePageState();
}

class _BankingHomePageState extends State<BankingHomePage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  void _copyAccountNumber() {
    final digits =
        widget.controller.accountNumber.replaceAll(RegExp(r'\s+'), '');
    Clipboard.setData(ClipboardData(text: digits));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Account number $digits copied'),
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
        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primaryOrange,
            onRefresh: c.loadDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.profile),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.brandNavy,
                          shape: BoxShape.circle,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good morning,',
                            style: AppTypography.captionMedium,
                          ),
                          Text(
                            c.accountHolderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CircleIconButton(
                      key: const Key('home_support_btn'),
                      icon: CpIconName.headset,
                      onTap: () => context.push(AppRoutes.supportChat),
                    ),
                    const SizedBox(width: 8),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _CircleIconButton(
                          key: const Key('home_notifications_btn'),
                          icon: CpIconName.bell,
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                        if (c.unreadNotificationCount > 0)
                          Positioned(
                            top: 8,
                            right: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Navy Balance Card (`7:579`)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    color: AppColors.brandNavy,
                    child: Stack(
                      children: [
                        Positioned(
                          top: -50,
                          right: -46,
                          child: IgnorePointer(
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryOrange,
                                  width: 18,
                                ),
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
                                    key: const Key('home_toggle_balance_eye'),
                                    onTap: c.toggleHideBalance,
                                    child: const CpIcon(
                                      CpIconName.eye,
                                      size: 16,
                                      color: AppColors.textOnDarkSubtle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  c.formattedBalance,
                                  key: const Key('home_balance_text'),
                                  style: AppTypography.displayMedium.copyWith(
                                    color: AppColors.surface,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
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
                                  Material(
                                    color: AppColors.surface
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      key: const Key('home_copy_account_btn'),
                                      onTap: _copyAccountNumber,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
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
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Actions (`7:554`)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _QuickActionItem(
                        key: const Key('qa_send'),
                        icon: CpIconName.transfer,
                        label: 'Send',
                        onTap: () {
                          c.setTransferMode(isCenterPointInternal: false);
                          context.push(AppRoutes.sendRecipient);
                        },
                      ),
                      _QuickActionItem(
                        key: const Key('qa_add_money'),
                        icon: CpIconName.plus,
                        label: 'Add money',
                        onTap: () => context.push(AppRoutes.addMoney),
                      ),
                      _QuickActionItem(
                        key: const Key('qa_airtime'),
                        icon: CpIconName.phone,
                        label: 'Airtime',
                        onTap: () => context.push(AppRoutes.buyAirtime),
                      ),
                      _QuickActionItem(
                        key: const Key('qa_data'),
                        icon: CpIconName.wifi,
                        label: 'Data',
                        onTap: () => context.push(AppRoutes.buyData),
                      ),
                      _QuickActionItem(
                        key: const Key('qa_bills'),
                        icon: CpIconName.receipt,
                        label: 'Bills',
                        onTap: () => context.push(AppRoutes.payElectricity),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Promo Banner (`7:563`)
                Material(
                  color: AppColors.warmPeachTint,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      final slug = widget.controller.handle
                          .replaceAll('@', '')
                          .trim();
                      final refLink = slug.isNotEmpty
                          ? 'https://centerpoint.ng/r/$slug'
                          : 'https://centerpoint.ng/r';
                      Clipboard.setData(ClipboardData(text: refLink));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Referral link copied — earn ₦500 per friend!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Invite friends, earn ₦500',
                                  style: AppTypography.inputValue.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.brandNavy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'For every friend who sends their first transfer.',
                                  style: AppTypography.captionMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: CpIcon(
                                CpIconName.users,
                                size: 22,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Recent Transactions Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent transactions',
                        style: AppTypography.titleLarge,
                      ),
                    ),
                    GestureDetector(
                      key: const Key('home_see_all_tx'),
                      onTap: () => context.go(AppRoutes.transactions),
                      child: Text(
                        'See all',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Recent Transactions Card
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
                  child: c.recentHomeTransactions.isEmpty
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
                                'Your transfers, deposits, and bill payments will appear here.',
                                textAlign: TextAlign.center,
                                style: AppTypography.captionMedium,
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            for (int i = 0;
                                i < c.recentHomeTransactions.length;
                                i++) ...[
                              if (i > 0)
                                const Divider(height: 1, color: AppColors.border),
                              TransactionRowTile(
                                transaction: c.recentHomeTransactions[i],
                                useHomeSubtitle: true,
                                onTap: () {
                                  c.selectTransaction(
                                    c.recentHomeTransactions[i],
                                  );
                                  context.push(AppRoutes.transactionDetails);
                                },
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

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

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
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
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.warmPeachTint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: CpIcon(
                  icon,
                  size: 22,
                  color: AppColors.primaryOrange,
                ),
              ),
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
