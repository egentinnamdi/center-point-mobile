import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../controllers/banking_controller.dart';
import '../widgets/transaction_row_tile.dart';

/// `APP-14` — Profile & Settings (Tab 4 inside [MainBankingShellPage]).
class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({
    super.key,
    required this.controller,
    this.onLogout,
  });

  final BankingController controller;
  final Future<void> Function()? onLogout;

  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Profile', style: AppTypography.headingLarge),
                const SizedBox(height: 12),

                // Profile Summary Card (`9:1085`)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.accountHolderName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c.accountNumber} · ${c.handle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.captionMedium,
                            ),
                            const SizedBox(height: 6),
                            CpStatusPill(
                              status: CpBadgeStatus.success,
                              label: c.tierLabel,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: const Key('profile_qr_btn'),
                        onPressed: () => context.push(AppRoutes.addMoney),
                        icon: const CpIcon(
                          CpIconName.qr,
                          size: 24,
                          color: AppColors.brandNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Primary Settings Card (`9:1141`)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _SettingsRow(
                        icon: CpIconName.chart,
                        title: 'Account limits',
                        subtitle: 'Tier 2 — upgrade to Tier 3',
                        onTap: () => _showToast(
                          context,
                          'Daily limit: ₦5,000,000 · Upgrade to Tier 3 coming soon',
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _SettingsRow(
                        icon: CpIconName.lock,
                        title: 'Security & PIN',
                        subtitle: 'Change PIN, devices',
                        onTap: () => _showToast(
                          context,
                          'Transaction PIN & trusted devices active',
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: CpIcon(
                                  CpIconName.face,
                                  size: 20,
                                  color: AppColors.brandNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Face ID for login',
                                style: AppTypography.labelMedium,
                              ),
                            ),
                            const SizedBox(width: 12),
                            CpSwitchPill(
                              key: const Key('profile_face_id_toggle'),
                              value: c.faceIdEnabled,
                              onChanged: c.toggleFaceId,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _SettingsRow(
                        icon: CpIconName.users,
                        title: 'Beneficiaries',
                        subtitle: '${c.savedBeneficiariesCount} saved',
                        onTap: () => context.push(AppRoutes.sendRecipient),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _SettingsRow(
                        icon: CpIconName.file,
                        title: 'Statements',
                        subtitle: 'Download PDF / CSV',
                        onTap: () => _showToast(
                          context,
                          'Statement download prepared (PDF / CSV)',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Secondary Card (`9:1173`)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _SettingsRow(
                        key: const Key('profile_open_business_btn'),
                        icon: CpIconName.building,
                        iconBg: AppColors.warmPeachTint,
                        iconColor: AppColors.primaryOrange,
                        title: 'Open a business account',
                        subtitle: 'Register a business account (KYB)',
                        onTap: () => context.push(AppRoutes.busDetails),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _SettingsRow(
                        icon: CpIconName.headset,
                        title: 'Help & support',
                        subtitle: 'Live chat with our support team',
                        onTap: () => context.push(AppRoutes.supportChat),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      InkWell(
                        key: const Key('profile_logout_btn'),
                        onTap: () async {
                          if (onLogout != null) {
                            await onLogout!();
                          }
                          if (!context.mounted) return;
                          context.go(AppRoutes.welcome);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.dangerBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: CpIcon(
                                    CpIconName.logout,
                                    size: 20,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Log out',
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconBg = AppColors.canvas,
    this.iconColor = AppColors.brandNavy,
  });

  final CpIconName icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CpIcon(icon, size: 20, color: iconColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const CpIcon(
              CpIconName.chevron,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
