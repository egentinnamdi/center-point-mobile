import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/center_point_logo.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../controllers/banking_controller.dart';

/// `APP-13` — Cards Coming Soon & Waitlist (Tab 3 inside [MainBankingShellPage]).
class CardsWaitlistPage extends StatelessWidget {
  const CardsWaitlistPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final joined = controller.cardWaitlistJoined;
        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Layered Verve Card Illustration (`9:966`)
                SizedBox(
                  height: 224,
                  child: Center(
                    child: SizedBox(
                      width: 300,
                      height: 210,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: 8,
                            right: 6,
                            child: Transform.rotate(
                              angle: 0.08,
                              child: Container(
                                width: 252,
                                height: 158,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 8,
                            bottom: 8,
                            child: Container(
                              width: 260,
                              height: 162,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.brandNavy,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const CenterPointLogo(
                                    variant: CpLogoVariant.horizontalWhite,
                                    height: 18,
                                  ),
                                  Text(
                                    '**** **** **** 4471',
                                    style: AppTypography.inputValue.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.surface,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          controller.accountHolderName
                                              .toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.captionMedium
                                              .copyWith(
                                            color: AppColors.textOnDarkSubtle,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'VERVE',
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                          color: AppColors.primaryOrange,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: CpStatusPill(
                    status: CpBadgeStatus.info,
                    label: 'Coming soon',
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Your Center Point card is on the way',
                  style: AppTypography.headingLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  'Join the waitlist and be first to get a virtual and physical card.',
                  style: AppTypography.bodyLarge,
                ),
                const SizedBox(height: 16),

                // Features Card (`9:1015`)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    children: [
                      _CardFeatureRow(
                        icon: CpIconName.card,
                        bgColor: AppColors.warmPeachTint,
                        iconColor: AppColors.primaryOrange,
                        title: 'Virtual card for online shopping',
                        subtitle: 'Instant, in-app',
                      ),
                      Divider(height: 1, color: AppColors.border),
                      _CardFeatureRow(
                        icon: CpIconName.shield,
                        bgColor: AppColors.successBg,
                        iconColor: AppColors.success,
                        title: 'Freeze & unfreeze anytime',
                        subtitle: 'Full control',
                      ),
                      Divider(height: 1, color: AppColors.border),
                      _CardFeatureRow(
                        icon: CpIconName.globe,
                        bgColor: AppColors.infoBg,
                        iconColor: AppColors.info,
                        title: 'Physical Verve debit card',
                        subtitle: 'Delivered to your door',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                CpButton(
                  key: const Key('cards_join_waitlist_btn'),
                  label: joined
                      ? 'You\'re on the waitlist ✓'
                      : 'Join the waitlist',
                  variant:
                      joined ? CpButtonVariant.dark : CpButtonVariant.primary,
                  isLoading: controller.isLoading,
                  onPressed: joined
                      ? null
                      : () async {
                          final ok = await controller.joinCardWaitlist();
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'You\'re on the Center Point Card waitlist!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardFeatureRow extends StatelessWidget {
  const _CardFeatureRow({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final CpIconName icon;
  final Color bgColor;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: CpIcon(icon, size: 18, color: iconColor),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.captionMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
