import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_numeric_keypad.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/otp_digit_box.dart';

/// `ONB-05 · Verify OTP` (`3:256`) — Presentation page.
class VerifyOtpPage extends StatelessWidget {
  const VerifyOtpPage({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  Future<void> _handleVerify(BuildContext context) async {
    final verified = await controller.verifyOtpCode();
    if (!context.mounted || !verified) return;
    context.go(controller.resolvePostOtpRoute());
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
              final code = controller.otpCode;
              final activeIndex = code.length < 6 ? code.length : 5;
              final devOtp = controller.devOtp;

              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(onBack: () => context.pop()),
                    const SizedBox(height: 18),
                    if (!controller.isSignInFlow) ...[
                      const CpStepProgressBar(currentStep: 2, totalSteps: 5),
                      const SizedBox(height: 18),
                    ],
                    const Text(
                      'Enter the 6-digit code',
                      style: AppTypography.headingLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sent by SMS to ${controller.formattedDestination}',
                      style: AppTypography.bodyLarge,
                    ),
                    if (devOtp != null && devOtp.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        key: const Key('sandbox_dev_otp_pill'),
                        onTap: () => controller.fillOtpCode(devOtp),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.infoBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Sandbox SMS code: $devOtp · Tap to autofill',
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.info,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (int i = 0; i < 6; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: OtpDigitBox(
                              digit: i < code.length ? code[i] : '',
                              isActive: i == activeIndex,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Didn’t get it?',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (controller.resendSeconds > 0)
                          Text(
                            'Resend in ${controller.formattedResendTimer}',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primaryOrange,
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: controller.resendOtpCode,
                            child: Text(
                              'Resend code',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.primaryOrange,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (controller.errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        controller.errorMessage!,
                        style: AppTypography.captionMedium.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                    const Spacer(),
                    CpNumericKeypad(
                      onDigitPressed: controller.appendOtpDigit,
                      onBackspacePressed: controller.deleteLastOtpDigit,
                    ),
                    const Spacer(),
                    CpButton(
                      label: 'Verify',
                      isLoading: controller.isLoading,
                      onPressed: controller.canVerifyOtp
                          ? () => _handleVerify(context)
                          : null,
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
