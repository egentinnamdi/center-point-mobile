import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cp_button.dart';
import 'cp_header.dart';
import 'cp_status_pill.dart';

/// Destination handoff screen for Phase 2/3 routes (`IND-01`, `BUS-01`, `APP-01`).
class CpPhasePlaceholderScreen extends StatelessWidget {
  const CpPhasePlaceholderScreen({
    super.key,
    required this.screenCode,
    required this.title,
    required this.subtitle,
  });

  final String screenCode;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CpHeader(
                title: screenCode,
                onBack: () => context.go(AppRoutes.welcome),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpStatusPill(
                      status: CpBadgeStatus.info,
                      label: '$screenCode · Next Phase',
                    ),
                    const SizedBox(height: 16),
                    Text(title, style: AppTypography.headingLarge),
                    const SizedBox(height: 8),
                    Text(subtitle, style: AppTypography.bodyLarge),
                  ],
                ),
              ),
              const Spacer(),
              CpButton(
                label: 'Restart Onboarding',
                variant: CpButtonVariant.secondary,
                onPressed: () => context.go(AppRoutes.welcome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
