import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../controllers/business_kyb_controller.dart';

/// `BUS-01 · Business details` (`4:236`).
class BusinessDetailsPage extends StatefulWidget {
  const BusinessDetailsPage({super.key, required this.controller});

  final BusinessKybController controller;

  @override
  State<BusinessDetailsPage> createState() => _BusinessDetailsPageState();
}

class _BusinessDetailsPageState extends State<BusinessDetailsPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _rcCtrl;
  late final TextEditingController _industryCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _nameCtrl = TextEditingController(text: c.businessName);
    _rcCtrl = TextEditingController(text: c.rcNumber);
    _industryCtrl = TextEditingController(text: c.industry);
    _emailCtrl = TextEditingController(text: c.businessEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rcCtrl.dispose();
    _industryCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _pickBusinessType() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Business type', style: AppTypography.titleLarge),
                const SizedBox(height: 12),
                for (final type in BusinessKybController.businessTypes)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(type, style: AppTypography.bodyMedium),
                    trailing: widget.controller.businessType == type
                        ? const CpIcon(
                            CpIconName.check,
                            size: 18,
                            color: AppColors.primaryOrange,
                          )
                        : null,
                    onTap: () {
                      widget.controller.selectBusinessType(type);
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.controller.saveBusinessDetails();
    if (!mounted || !ok) return;
    context.push(AppRoutes.busAddressTax);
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
                      title: 'Business details',
                      onBack: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.welcome),
                    ),
                    const SizedBox(height: 14),
                    const CpStepProgressBar(currentStep: 1, totalSteps: 4),
                    const SizedBox(height: 14),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tell us about your business',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Use the exact details on your CAC certificate.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 18),
                            CpTextField(
                              key: const Key('bus_name_input'),
                              label: 'Registered business name',
                              hintText: 'Enter registered business name',
                              controller: _nameCtrl,
                              onChanged: ctrl.updateBusinessName,
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Business type',
                              style: AppTypography.labelMedium,
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: _pickBusinessType,
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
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
                                  children: [
                                    Expanded(
                                      child: Text(
                                        ctrl.businessType,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.inputValue,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const CpIcon(
                                      CpIconName.chevronDown,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              key: const Key('bus_rc_input'),
                              label: 'RC / BN number',
                              hintText: 'e.g. RC 1234567',
                              controller: _rcCtrl,
                              onChanged: ctrl.updateRcNumber,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              label: 'Industry',
                              hintText: 'e.g. Retail, Logistics, Technology',
                              controller: _industryCtrl,
                              onChanged: ctrl.updateIndustry,
                            ),
                            const SizedBox(height: 14),
                            CpTextField(
                              label: 'Business email',
                              hintText: 'finance@yourcompany.com',
                              keyboardType: TextInputType.emailAddress,
                              controller: _emailCtrl,
                              onChanged: ctrl.updateBusinessEmail,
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
