import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/business_kyb_models.dart';
import '../controllers/business_kyb_controller.dart';

/// `BUS-05 · Review & submit` (`4:493`).
class BusinessReviewSubmitPage extends StatelessWidget {
  const BusinessReviewSubmitPage({super.key, required this.controller});

  final BusinessKybController controller;

  Future<void> _onSubmit(BuildContext context) async {
    final ok = await controller.submitForReview();
    if (!context.mounted || !ok) return;
    context.go(AppRoutes.pndHomeRestricted);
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
              final ctrl = controller;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(
                      title: 'Review',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Check and submit',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Our compliance team reviews business accounts within 1–2 working days.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 16),
                            _SummaryCard(
                              title: 'Business',
                              onEdit: () => context.push(AppRoutes.busDetails),
                              rows: [
                                ('Name', ctrl.businessName),
                                ('RC number', ctrl.rcNumber),
                                ('TIN', ctrl.tin),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _SummaryCard(
                              title: 'Directors',
                              onEdit: () =>
                                  context.push(AppRoutes.busDirectors),
                              rows: [
                                for (final d in ctrl.directors)
                                  (
                                    d.fullName,
                                    d.status == DirectorKycStatus.verified
                                        ? 'Verified'
                                        : 'Invite sent',
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _SummaryCard(
                              title: 'Documents',
                              onEdit: () =>
                                  context.push(AppRoutes.busDocuments),
                              rows: [
                                (
                                  'Uploaded',
                                  '${ctrl.uploadedDocumentCount} of ${ctrl.documents.length}',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              key: const Key('bus_confirm_checkbox'),
                              behavior: HitTestBehavior.opaque,
                              onTap: ctrl.toggleAuthorizedConfirmed,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: ctrl.authorizedConfirmed
                                          ? AppColors.primaryOrange
                                          : AppColors.surface,
                                      borderRadius: BorderRadius.circular(6),
                                      border: ctrl.authorizedConfirmed
                                          ? null
                                          : Border.all(
                                              color: AppColors.border,
                                              width: 1.5,
                                            ),
                                    ),
                                    alignment: Alignment.center,
                                    child: ctrl.authorizedConfirmed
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
                                      'I confirm these details are correct and I’m authorised to open this account for ${ctrl.businessName}.',
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (ctrl.errorMessage != null) ...[
                              const SizedBox(height: 10),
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
                      label: 'Submit for review',
                      isLoading: ctrl.isLoading,
                      onPressed: ctrl.authorizedConfirmed
                          ? () => _onSubmit(context)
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.onEdit,
    required this.rows,
  });

  final String title;
  final VoidCallback onEdit;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.titleLarge)),
              GestureDetector(
                onTap: onEdit,
                child: Text(
                  'Edit',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primaryOrange,
                  ),
                ),
              ),
            ],
          ),
          for (final (label, value) in rows) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
