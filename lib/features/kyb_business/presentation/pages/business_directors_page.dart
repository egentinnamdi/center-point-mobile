import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/business_kyb_models.dart';
import '../controllers/business_kyb_controller.dart';

/// `BUS-03 · Directors & owners` (`4:351` / `Who runs the business?`).
class BusinessDirectorsPage extends StatelessWidget {
  const BusinessDirectorsPage({super.key, required this.controller});

  final BusinessKybController controller;

  void _openAddDirectorSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final shareCtrl = TextEditingController();
    final contactCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add another director', style: AppTypography.titleLarge),
              const SizedBox(height: 16),
              CpTextField(
                label: 'Full name',
                hintText: 'Enter director full name',
                controller: nameCtrl,
              ),
              const SizedBox(height: 12),
              CpTextField(
                label: 'Shareholding (%)',
                hintText: 'e.g. 50',
                keyboardType: TextInputType.number,
                controller: shareCtrl,
              ),
              const SizedBox(height: 12),
              CpTextField(
                label: 'Email or phone',
                hintText: 'name@company.com or 080...',
                controller: contactCtrl,
              ),
              const SizedBox(height: 18),
              CpButton(
                label: 'Send verification invite',
                onPressed: () async {
                  final ok = await controller.addDirector(
                    fullName: nameCtrl.text,
                    sharePercent: int.tryParse(shareCtrl.text) ?? 25,
                    emailOrPhone: contactCtrl.text,
                  );
                  if (sheetCtx.mounted && ok) {
                    Navigator.of(sheetCtx).pop();
                  }
                },
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      shareCtrl.dispose();
      contactCtrl.dispose();
    });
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
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(
                      title: 'Directors',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 14),
                    const CpStepProgressBar(currentStep: 3, totalSteps: 4),
                    const SizedBox(height: 14),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Who runs the business?',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Add all directors and owners with 25%+ shares.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 18),
                            if (controller.directors.isEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  'No directors added yet. Tap below to add the business owner or directors holding 25% or more.',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ] else ...[
                              for (final director in controller.directors) ...[
                                _DirectorCard(director: director),
                                const SizedBox(height: 12),
                              ],
                            ],
                            CpButton(
                              label: controller.directors.isEmpty
                                  ? 'Add director'
                                  : 'Add another director',
                              variant: CpButtonVariant.secondary,
                              height: 52,
                              leading: const CpIcon(
                                CpIconName.plus,
                                size: 20,
                                color: AppColors.brandNavy,
                              ),
                              onPressed: () => _openAddDirectorSheet(context),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.warningBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  CpIcon(
                                    CpIconName.alert,
                                    size: 20,
                                    color: AppColors.warning,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Every director or shareholder with 25% or more must verify their BVN and take a selfie. We’ll send them a secure link.',
                                      style: AppTypography.captionMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Continue',
                      onPressed: () => context.push(AppRoutes.busDocuments),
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

class _DirectorCard extends StatelessWidget {
  const _DirectorCard({required this.director});

  final BusinessDirector director;

  @override
  Widget build(BuildContext context) {
    final isVerified = director.status == DirectorKycStatus.verified;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.warmPeachTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              director.initials,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primaryOrange,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  director.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.inputValue.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  director.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.captionMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CpStatusPill(
            status: isVerified ? CpBadgeStatus.success : CpBadgeStatus.pending,
            label: isVerified ? 'Verified' : 'Invite sent',
          ),
        ],
      ),
    );
  }
}
