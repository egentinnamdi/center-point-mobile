import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/business_suite_models.dart';
import '../controllers/business_suite_controller.dart';

/// `BIZ-03` — Bulk Transfer CSV Preview & Dual-Approval Submission.
class BusinessBulkTransferPage extends StatefulWidget {
  const BusinessBulkTransferPage({
    super.key,
    required this.controller,
  });

  final BusinessSuiteController controller;

  @override
  State<BusinessBulkTransferPage> createState() =>
      _BusinessBulkTransferPageState();
}

class _BusinessBulkTransferPageState extends State<BusinessBulkTransferPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  Future<void> _onSubmitForApproval() async {
    final ok = await widget.controller.submitBulkTransfer();
    if (ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Bulk transfer submitted to Approvals queue'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      context.pushReplacement(AppRoutes.bizApprovals);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final batch = c.bulkBatch;
        final allRecipients = batch?.previewRecipients ?? const [];
        final visibleRecipients = c.showAllBulkRecipients
            ? allRecipients
            : allRecipients.take(3).toList();
        final remainingCount =
            (batch?.totalRecipientsCount ?? allRecipients.length) -
                visibleRecipients.length;

        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CpHeader(
                          title: 'Bulk transfer',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 14),

                        // Validated CSV Upload Card (`10:1238`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 24,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warmSurfaceTint,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryOrange,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.warmPeachTint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Center(
                                  child: CpIcon(
                                    CpIconName.file,
                                    size: 24,
                                    color: AppColors.primaryOrange,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                batch?.fileName ?? 'salaries_oct_2026.csv',
                                style: AppTypography.inputValue.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${batch?.totalRecipientsCount ?? allRecipients.length} recipients · validated',
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Recipients Card (`10:1267`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              for (int i = 0; i < visibleRecipients.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: Color(
                                            visibleRecipients[i].avatarBgHex,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            visibleRecipients[i].initials,
                                            style: AppTypography.labelMedium
                                                .copyWith(
                                              color: AppColors.brandNavy,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              visibleRecipients[i].name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.labelMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${visibleRecipients[i].bankShortName} · ${visibleRecipients[i].accountNumber}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  AppTypography.captionMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        BusinessNairaFormatter.formatWhole(
                                          visibleRecipients[i].amountNaira,
                                        ),
                                        style: AppTypography.labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (allRecipients.length > 3) ...[
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                InkWell(
                                  key: const Key('biz_bulk_view_all'),
                                  onTap: c.toggleShowAllBulkRecipients,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            c.showAllBulkRecipients
                                                ? 'Showing all ${allRecipients.length} recipients'
                                                : '+ $remainingCount more recipients',
                                            style: AppTypography.labelMedium,
                                          ),
                                        ),
                                        Text(
                                          c.showAllBulkRecipients
                                              ? 'Show less'
                                              : 'View all',
                                          style: AppTypography.labelMedium
                                              .copyWith(
                                            color: AppColors.primaryOrange,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Total Navy Bar (`10:1274`)
                        if (batch != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.brandNavy,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total (incl. ${BusinessNairaFormatter.formatWhole(batch.totalFeesNaira)} fees)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.captionMedium
                                            .copyWith(
                                          color: AppColors.textOnDarkSubtle,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          BusinessNairaFormatter.formatWhole(
                                            batch.totalNaira,
                                          ),
                                          style: AppTypography.keypadDigit
                                              .copyWith(
                                            color: AppColors.surface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (batch.requiredApprovals >= 2)
                                  CpStatusPill(
                                    status: CpBadgeStatus.pending,
                                    label:
                                        'Needs ${batch.requiredApprovals} approvals',
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: CpButton(
                    key: const Key('biz_bulk_submit_btn'),
                    label: 'Submit for approval',
                    isLoading: c.isLoading,
                    onPressed: batch != null ? _onSubmitForApproval : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
