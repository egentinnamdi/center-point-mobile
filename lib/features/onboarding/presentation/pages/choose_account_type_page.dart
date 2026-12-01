import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/account_type.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/account_type_option_card.dart';

/// `ONB-03 · Choose account type` (`3:134`) — Presentation page.
class ChooseAccountTypePage extends StatelessWidget {
  const ChooseAccountTypePage({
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
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final selected = controller.selectedAccountType;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(onBack: () => context.pop()),
                    const SizedBox(height: 20),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'How will you use Center Point?',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'You can add the other account type later from Profile.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            AccountTypeOptionCard(
                              key: const Key('account_type_individual'),
                              icon: CpIconName.user,
                              title: 'Individual',
                              subtitle: 'For personal spending & savings',
                              bullets: const [
                                'Sign up with BVN or NIN + selfie',
                                'Tier 1 limit ₦50,000 / day to start',
                              ],
                              isSelected: selected == AccountType.individual,
                              onTap: () => controller
                                  .selectAccountType(AccountType.individual),
                            ),
                            const SizedBox(height: 20),
                            AccountTypeOptionCard(
                              key: const Key('account_type_business'),
                              icon: CpIconName.building,
                              title: 'Business',
                              subtitle: 'For registered businesses & sole props',
                              bullets: const [
                                'CAC certificate, TIN & director KYC',
                                'Team access, bulk transfers, statements',
                              ],
                              isSelected: selected == AccountType.business,
                              onTap: () => controller
                                  .selectAccountType(AccountType.business),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Continue',
                      onPressed: () => context.push(AppRoutes.phoneNumber),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
