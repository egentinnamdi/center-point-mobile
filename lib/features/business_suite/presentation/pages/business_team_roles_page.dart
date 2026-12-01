import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/business_suite_models.dart';
import '../controllers/business_suite_controller.dart';

/// `BIZ-02` — Business Team & Roles + Approval Rule Config.
class BusinessTeamRolesPage extends StatefulWidget {
  const BusinessTeamRolesPage({
    super.key,
    required this.controller,
  });

  final BusinessSuiteController controller;

  @override
  State<BusinessTeamRolesPage> createState() => _BusinessTeamRolesPageState();
}

class _BusinessTeamRolesPageState extends State<BusinessTeamRolesPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  Future<void> _openInviteSheet() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    var selectedRole = BusinessTeamRole.approver;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                16,
                24,
                24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Invite team member',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.brandNavy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CpTextField(
                    key: const Key('invite_member_name'),
                    label: 'Full name',
                    hintText: 'e.g. Kola Adeyemi',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: 12),
                  CpTextField(
                    key: const Key('invite_member_email'),
                    label: 'Work email',
                    hintText: 'kola@okaforventures.ng',
                    keyboardType: TextInputType.emailAddress,
                    controller: emailCtrl,
                  ),
                  const SizedBox(height: 12),
                  const Text('Role', style: AppTypography.labelMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final role in [
                        BusinessTeamRole.admin,
                        BusinessTeamRole.approver,
                        BusinessTeamRole.viewer,
                      ])
                        ChoiceChip(
                          label: Text(role.label),
                          selected: selectedRole == role,
                          onSelected: (_) =>
                              setModalState(() => selectedRole = role),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CpButton(
                    key: const Key('invite_member_submit'),
                    label: 'Send invite',
                    onPressed: () async {
                      final ok = await widget.controller.inviteTeamMember(
                        name: nameCtrl.text,
                        email: emailCtrl.text,
                        role: selectedRole,
                      );
                      if (ok && sheetCtx.mounted) {
                        Navigator.of(sheetCtx).pop();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  Future<void> _openEditApprovalRuleSheet() async {
    var threshold = widget.controller.approvalRule.thresholdNaira;
    var requiredCount = widget.controller.approvalRule.requiredApprovals;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Edit approval rule',
                      style: AppTypography.titleLarge.copyWith(
                        color: AppColors.brandNavy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Transfer threshold',
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final amount in [250000, 500000, 1000000])
                          ChoiceChip(
                            label: Text(BusinessNairaFormatter.formatWhole(amount)),
                            selected: threshold == amount,
                            onSelected: (_) =>
                                setModalState(() => threshold = amount),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Approvals needed',
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final count in [1, 2, 3])
                          ChoiceChip(
                            label: Text(
                              '$count approval${count > 1 ? 's' : ''}',
                            ),
                            selected: requiredCount == count,
                            onSelected: (_) =>
                                setModalState(() => requiredCount = count),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CpButton(
                      label: 'Save rule',
                      onPressed: () async {
                        final ok = await widget.controller.updateApprovalRule(
                          thresholdNaira: threshold,
                          requiredApprovals: requiredCount,
                        );
                        if (ok && sheetCtx.mounted) {
                          Navigator.of(sheetCtx).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final rule = c.approvalRule;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CpHeader(
                    title: 'Team',
                    onBack: () => context.pop(),
                  ),
                  const SizedBox(height: 16),

                  // Members Count + Invite Pill (`10:1215`)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${c.teamMembers.length} members',
                          style: AppTypography.keypadDigit.copyWith(
                            color: AppColors.brandNavy,
                          ),
                        ),
                      ),
                      Material(
                        color: AppColors.brandNavy,
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: const Key('biz_team_invite_btn'),
                          onTap: _openInviteSheet,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CpIcon(
                                  CpIconName.plus,
                                  size: 16,
                                  color: AppColors.surface,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Invite',
                                  style: AppTypography.captionMedium.copyWith(
                                    color: AppColors.surface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Team Members Card (`10:1193`)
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
                        for (int i = 0; i < c.teamMembers.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppColors.border),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Color(c.teamMembers[i].avatarBgHex),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      c.teamMembers[i].initials,
                                      style: AppTypography.labelMedium.copyWith(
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
                                        c.teamMembers[i].name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.labelMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.teamMembers[i].subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.captionMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.borderSubtle,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    c.teamMembers[i].role.label,
                                    style: AppTypography.captionMedium.copyWith(
                                      color: AppColors.brandNavy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Approval Rule Card (`10:1203`)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.infoBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: CpIcon(
                              CpIconName.shield,
                              size: 18,
                              color: AppColors.info,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Approval rule',
                                style: AppTypography.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Transfers above ${BusinessNairaFormatter.formatWhole(rule.thresholdNaira)} need ${rule.requiredApprovals} approval${rule.requiredApprovals > 1 ? 's' : ''} (${rule.approverRolesSummary}).',
                                style: AppTypography.captionMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          key: const Key('biz_edit_approval_rule'),
                          onTap: _openEditApprovalRuleSheet,
                          child: Text(
                            'Edit',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
