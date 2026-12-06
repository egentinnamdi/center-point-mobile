import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_numeric_keypad.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-04 · Create PIN` (`3:473`).
class CreatePinPage extends StatelessWidget {
  const CreatePinPage({super.key, required this.controller});

  final IndividualKycController controller;

  Future<void> _handleDigit(BuildContext context, String digit) async {
    final completed = controller.appendPinDigit(digit);
    if (!completed) return;
    final ok = await controller.submitPin();
    if (!context.mounted || !ok) return;
    context.go(AppRoutes.indAccountCreatedPnd);
  }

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
              final pinLen = controller.pin.length;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(onBack: () => context.pop()),
                    const SizedBox(height: 18),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.warmPeachTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: const CpIcon(
                        CpIconName.lock,
                        size: 30,
                        color: AppColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Create your transaction PIN',
                      style: AppTypography.headingLarge,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'You’ll use this 4-digit PIN to approve every transfer and payment.',
                      style: AppTypography.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: controller.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.primaryOrange,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (int i = 0; i < 4; i++) ...[
                                  if (i > 0) const SizedBox(width: 20),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i < pinLen
                                          ? AppColors.primaryOrange
                                          : Colors.transparent,
                                      border: i < pinLen
                                          ? null
                                          : Border.all(
                                              color: AppColors.border,
                                              width: 2,
                                            ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                    if (controller.errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dangerBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          controller.errorMessage!,
                          textAlign: TextAlign.center,
                          style: AppTypography.captionMedium.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    CpNumericKeypad(
                      onDigitPressed: (d) => _handleDigit(context, d),
                      onBackspacePressed: controller.deletePinDigit,
                    ),
                    const SizedBox(height: 12),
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
