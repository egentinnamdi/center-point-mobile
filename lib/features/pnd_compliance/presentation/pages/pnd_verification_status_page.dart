import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/pnd_compliance_snapshot.dart';
import '../controllers/pnd_compliance_controller.dart';

/// `PND-03 · Verification status` (`5:671`).
class PndVerificationStatusPage extends StatefulWidget {
  const PndVerificationStatusPage({super.key, required this.controller});

  final PndComplianceController controller;

  @override
  State<PndVerificationStatusPage> createState() =>
      _PndVerificationStatusPageState();
}

class _PndVerificationStatusPageState extends State<PndVerificationStatusPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncStatus();
    });
  }

  Future<void> _syncStatus() async {
    await widget.controller.refreshStatus();
    if (!mounted) return;
    final snap = widget.controller.snapshot;
    if (!snap.pndActive || snap.reviewStatus == 'approved') {
      context.go(AppRoutes.pndApproved);
    } else if (snap.reviewStatus == 'action_needed') {
      context.push(AppRoutes.pndActionNeeded);
    }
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
              final data = widget.controller.snapshot;
              return RefreshIndicator(
                color: AppColors.primaryOrange,
                onRefresh: _syncStatus,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CpHeader(
                        title: 'Verification',
                        onBack: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.pndHomeRestricted),
                        trailing: IconButton(
                          tooltip: 'Refresh status',
                          icon: const Icon(
                            Icons.refresh_rounded,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                          onPressed: _syncStatus,
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account status',
                                style: AppTypography.captionMedium,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Almost there',
                                style: AppTypography.headingLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        CpStatusPill(
                          status: CpBadgeStatus.info,
                          label: data.statusBadgeLabel,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < data.timelineSteps.length; i++)
                            _TimelineStepRow(
                              step: data.timelineSteps[i],
                              isLast: i == data.timelineSteps.length - 1,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(AppRoutes.supportChat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const CpIcon(
                                CpIconName.headset,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Need help?',
                                    style: AppTypography.labelMedium,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Chat with our support team',
                                    style: AppTypography.captionMedium,
                                  ),
                                ],
                              ),
                            ),
                            const CpIcon(
                              CpIconName.chevron,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.controller.allowPreviewControls) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            key: const Key('preview_pnd_action_needed'),
                            label: const Text('Preview: Action needed'),
                            backgroundColor: AppColors.dangerBg,
                            labelStyle: AppTypography.captionMedium.copyWith(
                              color: AppColors.danger,
                            ),
                            side: BorderSide.none,
                            onPressed: () =>
                                context.push(AppRoutes.pndActionNeeded),
                          ),
                          ActionChip(
                            key: const Key('preview_pnd_approved'),
                            label: const Text('Preview: Approved'),
                            backgroundColor: AppColors.successBg,
                            labelStyle: AppTypography.captionMedium.copyWith(
                              color: AppColors.success,
                            ),
                            side: BorderSide.none,
                            onPressed: () => context.push(AppRoutes.pndApproved),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.step,
    required this.isLast,
  });

  final VerificationTimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, CpIconName icon, Color railColor) =
        switch (step.state) {
      VerificationStepState.completed => (
          AppColors.successBg,
          AppColors.success,
          CpIconName.check,
          AppColors.success,
        ),
      VerificationStepState.inProgress => (
          AppColors.infoBg,
          AppColors.info,
          CpIconName.more,
          AppColors.border,
        ),
      VerificationStepState.locked => (
          AppColors.borderSubtle,
          AppColors.textSecondary,
          CpIconName.lock,
          AppColors.border,
        ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: CpIcon(icon, size: 16, color: fg),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 28,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: railColor,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: AppTypography.inputValue.copyWith(
                    fontWeight: FontWeight.w500,
                    color: step.state == VerificationStepState.locked
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(step.subtitle, style: AppTypography.captionMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
