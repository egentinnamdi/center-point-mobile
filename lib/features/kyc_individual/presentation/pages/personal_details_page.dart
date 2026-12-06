import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-01 · Personal details` (`3:308`).
class PersonalDetailsPage extends StatefulWidget {
  const PersonalDetailsPage({super.key, required this.controller});

  final IndividualKycController controller;

  @override
  State<PersonalDetailsPage> createState() => _PersonalDetailsPageState();
}

class _PersonalDetailsPageState extends State<PersonalDetailsPage> {
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _referralCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _firstNameCtrl = TextEditingController(text: c.firstName);
    _lastNameCtrl = TextEditingController(text: c.lastName);
    _dobCtrl = TextEditingController(text: c.dateOfBirth);
    _addressCtrl = TextEditingController(text: c.address);
    _emailCtrl = TextEditingController(text: c.email);
    _referralCtrl = TextEditingController(text: c.referralCode);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _dobCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.controller.submitPersonalDetails();
    if (!mounted || !ok) return;
    context.push(AppRoutes.indBvnNin);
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
                    CpHeader(
                      title: 'Personal details',
                      onBack: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.welcome),
                    ),
                    const SizedBox(height: 14),
                    const CpStepProgressBar(currentStep: 3, totalSteps: 5),
                    const SizedBox(height: 14),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tell us about you',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Use the name on your BVN / NIN.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 18),
                            CpTextField(
                              key: const Key('ind_first_name'),
                              label: 'First name',
                              hintText: 'Enter first name',
                              controller: _firstNameCtrl,
                              onChanged: ctrl.updateFirstName,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('ind_last_name'),
                              label: 'Last name',
                              hintText: 'Enter last name',
                              controller: _lastNameCtrl,
                              onChanged: ctrl.updateLastName,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('ind_dob'),
                              label: 'Date of birth',
                              hintText: 'DD / MM / YYYY',
                              controller: _dobCtrl,
                              onChanged: ctrl.updateDateOfBirth,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Gender',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _GenderChoiceChip(
                                    key: const Key('ind_gender_male'),
                                    label: 'Male',
                                    selected: ctrl.gender == 'male',
                                    onTap: () => ctrl.selectGender('male'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _GenderChoiceChip(
                                    key: const Key('ind_gender_female'),
                                    label: 'Female',
                                    selected: ctrl.gender == 'female',
                                    onTap: () => ctrl.selectGender('female'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('ind_address'),
                              label: 'Residential address',
                              hintText: 'Enter residential address',
                              controller: _addressCtrl,
                              onChanged: ctrl.updateAddress,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('ind_email'),
                              label: 'Email address',
                              hintText: 'you@example.com',
                              keyboardType: TextInputType.emailAddress,
                              controller: _emailCtrl,
                              onChanged: ctrl.updateEmail,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('ind_referral'),
                              label: 'Referral code (optional)',
                              hintText: 'Enter referral code',
                              controller: _referralCtrl,
                              onChanged: ctrl.updateReferralCode,
                            ),
                            if (ctrl.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                ctrl.errorMessage!,
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Continue',
                      isLoading: ctrl.isLoading,
                      onPressed: _onContinue,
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

class _GenderChoiceChip extends StatelessWidget {
  const _GenderChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.brandNavy : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
