import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/welcome_illustration_card.dart';

/// `ONB-02 · Welcome` (`3:65`) — Presentation page.
class WelcomePage extends StatelessWidget {
  const WelcomePage({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Expanded(child: WelcomeIllustrationCard()),
                      SizedBox(height: 20),
                      _PagerDots(),
                      SizedBox(height: 20),
                      Text(
                        'Send money in seconds',
                        style: AppTypography.headingLarge,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Transfers to any Nigerian bank, airtime, data and bills — all in one simple app.',
                        style: AppTypography.bodyLarge,
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
                CpButton(
                  label: 'Get started',
                  variant: CpButtonVariant.primary,
                  onPressed: () {
                    controller.beginGetStarted();
                    context.push(AppRoutes.chooseAccountType);
                  },
                ),
                const SizedBox(height: 12),
                CpButton(
                  label: 'I already have an account',
                  variant: CpButtonVariant.ghost,
                  onPressed: () {
                    controller.beginSignIn();
                    context.push(AppRoutes.phoneNumber);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PagerDots extends StatelessWidget {
  const _PagerDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.primaryOrange,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
