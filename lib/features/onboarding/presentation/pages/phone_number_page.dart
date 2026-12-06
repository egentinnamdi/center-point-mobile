import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/phone_input_formatter.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../controllers/onboarding_controller.dart';

/// `ONB-04 · Phone number` (`3:181`) — Presentation page.
class PhoneNumberPage extends StatefulWidget {
  const PhoneNumberPage({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  State<PhoneNumberPage> createState() => _PhoneNumberPageState();
}

class _PhoneNumberPageState extends State<PhoneNumberPage> {
  late final TextEditingController _phoneController;
  late final FocusNode _phoneFocusNode;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(
      text: widget.controller.phoneNumber,
    );
    _phoneFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    FocusScope.of(context).unfocus();
    final sent = await widget.controller.requestOtpCode();
    if (!mounted || !sent) return;
    context.push(AppRoutes.verifyOtp);
  }

  void _showCountryPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select country code', style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Nigeria (NG)', style: AppTypography.labelMedium),
                  trailing: const Text('+234', style: AppTypography.inputValue),
                  onTap: () {
                    widget.controller.setCountry(iso: 'NG', dialCode: '+234');
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final ctrl = widget.controller;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(onBack: () => context.pop()),
                    const SizedBox(height: 16),
                    if (!ctrl.isSignInFlow) ...[
                      const CpStepProgressBar(currentStep: 1, totalSteps: 5),
                      const SizedBox(height: 16),
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ctrl.isSignInFlow
                                  ? 'Welcome back'
                                  : 'What’s your phone number?',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              ctrl.isSignInFlow
                                  ? 'Enter your phone number and we’ll send a 6-digit code to sign you in.'
                                  : 'We’ll text you a 6-digit code to confirm it’s you.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Phone number',
                              style: AppTypography.labelMedium,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: _showCountryPicker,
                                  child: Container(
                                    height: 52,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          ctrl.countryIso,
                                          style: AppTypography.labelMedium
                                              .copyWith(
                                                color: AppColors.brandNavy,
                                              ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          ctrl.dialCode,
                                          style: AppTypography.inputValue,
                                        ),
                                        const SizedBox(width: 6),
                                        const CpIcon(
                                          CpIconName.chevronDown,
                                          size: 16,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: TextField(
                                      key: const Key('phone_number_input'),
                                      controller: _phoneController,
                                      focusNode: _phoneFocusNode,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        const NigerianPhoneInputFormatter(),
                                      ],
                                      onChanged: ctrl.updatePhoneNumber,
                                      style: AppTypography.inputValue,
                                      cursorColor: AppColors.primaryOrange,
                                      decoration: const InputDecoration(
                                        hintText: '800 000 0000',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!ctrl.isSignInFlow) ...[
                              const SizedBox(height: 16),
                              GestureDetector(
                                key: const Key('terms_checkbox'),
                                behavior: HitTestBehavior.opaque,
                                onTap: ctrl.toggleTermsAgreement,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: ctrl.agreedToTerms
                                            ? AppColors.primaryOrange
                                            : AppColors.surface,
                                        borderRadius: BorderRadius.circular(6),
                                        border: ctrl.agreedToTerms
                                            ? null
                                            : Border.all(
                                                color: AppColors.border,
                                                width: 1.5,
                                              ),
                                      ),
                                      alignment: Alignment.center,
                                      child: ctrl.agreedToTerms
                                          ? const CpIcon(
                                              CpIconName.check,
                                              size: 14,
                                              color: AppColors.surface,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'I agree to Center Point’s Terms of Use and Privacy Policy.',
                                        style: AppTypography.bodyMedium.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (ctrl.errorMessage != null) ...[
                              const SizedBox(height: 12),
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
                                  ctrl.errorMessage!,
                                  style: AppTypography.captionMedium.copyWith(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Send code',
                      isLoading: ctrl.isLoading,
                      onPressed: ctrl.isLoading ? null : _handleSendCode,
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
