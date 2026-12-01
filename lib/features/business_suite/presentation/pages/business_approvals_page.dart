import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/business_suite_models.dart';
import '../controllers/business_suite_controller.dart';

/// `BIZ-04` — Maker-Checker Multi-User Approval Queue.
class BusinessApprovalsPage extends StatefulWidget {
  const BusinessApprovalsPage({
    super.key,
    required this.controller,
  });

  final BusinessSuiteController controller;

  @override
  State<BusinessApprovalsPage> createState() => _BusinessApprovalsPageState();
}

class _BusinessApprovalsPageState extends State<BusinessApprovalsPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final items = c.filteredApprovals;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CpHeader(
                    title: 'Approvals',
                    onBack: () {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      context.pop();
                    },
                  ),
                  const SizedBox(height: 14),

                  // 3-Way Segmented Control (`10:1299`)
                  Container(
                    height: 46,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _ApprovalTab(
                          key: const Key('biz_approval_tab_pending'),
                          label: 'Pending (${c.pendingApprovalsCount})',
                          isActive: c.selectedApprovalTab ==
                              BusinessApprovalStatus.pending,
                          onTap: () =>
                              c.setApprovalTab(BusinessApprovalStatus.pending),
                        ),
                        const SizedBox(width: 4),
                        _ApprovalTab(
                          key: const Key('biz_approval_tab_approved'),
                          label: 'Approved',
                          isActive: c.selectedApprovalTab ==
                              BusinessApprovalStatus.approved,
                          onTap: () =>
                              c.setApprovalTab(BusinessApprovalStatus.approved),
                        ),
                        const SizedBox(width: 4),
                        _ApprovalTab(
                          key: const Key('biz_approval_tab_declined'),
                          label: 'Declined',
                          isActive: c.selectedApprovalTab ==
                              BusinessApprovalStatus.declined,
                          onTap: () =>
                              c.setApprovalTab(BusinessApprovalStatus.declined),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const CpIcon(
                            CpIconName.check,
                            size: 28,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Nothing in ${c.selectedApprovalTab.label}',
                            style: AppTypography.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'New transfer requests requiring sign-off appear here.',
                            textAlign: TextAlign.center,
                            style: AppTypography.captionMedium,
                          ),
                        ],
                      ),
                    )
                  else
                    for (int i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      _ApprovalCard(
                        item: items[i],
                        onApprove: () async {
                          final ok = await c.decideApproval(
                            item: items[i],
                            approve: true,
                          );
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${items[i].title} approved and queued for payout',
                                  ),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          }
                        },
                        onDecline: () async {
                          final ok = await c.decideApproval(
                            item: items[i],
                            approve: false,
                          );
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text('${items[i].title} declined'),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          }
                        },
                      ),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ApprovalTab extends StatelessWidget {
  const _ApprovalTab({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: isActive ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.labelMedium.copyWith(
                color: isActive ? AppColors.brandNavy : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.item,
    required this.onApprove,
    required this.onDecline,
  });

  final BusinessApprovalItem item;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.inputValue.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                BusinessNairaFormatter.formatWhole(item.amountNaira),
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.brandNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const CpIcon(
                CpIconName.user,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Requested by ${item.requestedBy} · ${item.approvedCount} of ${item.requiredCount} approved',
                  style: AppTypography.captionMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (item.status == BusinessApprovalStatus.pending)
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('approval_decline_${item.id}'),
                      onTap: onDecline,
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Decline',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('approval_approve_${item.id}'),
                      onTap: onApprove,
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Approve',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: CpStatusPill(
                status: item.status == BusinessApprovalStatus.approved
                    ? CpBadgeStatus.success
                    : CpBadgeStatus.failed,
                label: item.status == BusinessApprovalStatus.approved
                    ? 'Approved · Dispatched'
                    : 'Declined',
              ),
            ),
        ],
      ),
    );
  }
}
