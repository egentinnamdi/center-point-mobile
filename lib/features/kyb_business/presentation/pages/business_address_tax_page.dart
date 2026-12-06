import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../controllers/business_kyb_controller.dart';

/// `BUS-02 · Address & tax` (`4:290` — cleanly separated from Directors `BUS-03`).
class BusinessAddressTaxPage extends StatefulWidget {
  const BusinessAddressTaxPage({super.key, required this.controller});

  final BusinessKybController controller;

  @override
  State<BusinessAddressTaxPage> createState() => _BusinessAddressTaxPageState();
}

class _BusinessAddressTaxPageState extends State<BusinessAddressTaxPage> {
  late final TextEditingController _addressCtrl;
  late final TextEditingController _stateLgaCtrl;
  late final TextEditingController _tinCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _addressCtrl = TextEditingController(text: c.registeredAddress);
    _stateLgaCtrl = TextEditingController(text: c.stateLga);
    _tinCtrl = TextEditingController(text: c.tin);
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _stateLgaCtrl.dispose();
    _tinCtrl.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.controller.saveAddressAndTax();
    if (!mounted || !ok) return;
    context.push(AppRoutes.busDirectors);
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
                      title: 'Address & tax',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 14),
                    const CpStepProgressBar(currentStep: 2, totalSteps: 4),
                    const SizedBox(height: 14),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Where is the business?',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'We’ll confirm this address with a recent utility bill.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 18),
                            CpTextField(
                              label: 'Registered address',
                              hintText: 'Enter street address',
                              controller: _addressCtrl,
                              onChanged: ctrl.updateRegisteredAddress,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              label: 'State · LGA',
                              hintText: 'e.g. Lagos · Ikeja',
                              controller: _stateLgaCtrl,
                              onChanged: ctrl.updateStateLga,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              label: 'Tax ID (TIN)',
                              hintText: 'Enter FIRS Tax Identification Number',
                              controller: _tinCtrl,
                              onChanged: ctrl.updateTin,
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Expected monthly volume',
                              style: AppTypography.labelMedium,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final option
                                    in BusinessKybController
                                        .monthlyVolumeOptions)
                                  GestureDetector(
                                    onTap: () =>
                                        ctrl.selectMonthlyVolume(option),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 150,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: ctrl.expectedMonthlyVolume ==
                                                option
                                            ? AppColors.brandNavy
                                            : AppColors.surface,
                                        borderRadius: BorderRadius.circular(999),
                                        border:
                                            ctrl.expectedMonthlyVolume == option
                                                ? null
                                                : Border.all(
                                                    color: AppColors.border,
                                                  ),
                                      ),
                                      child: Text(
                                        option,
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                              color:
                                                  ctrl.expectedMonthlyVolume ==
                                                          option
                                                      ? AppColors.surface
                                                      : AppColors.textPrimary,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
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
