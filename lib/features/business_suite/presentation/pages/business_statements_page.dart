import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/business_suite_models.dart';
import '../controllers/business_suite_controller.dart';

/// `BIZ-05` — Business Statements Generator (PDF / CSV / Excel + Monthly Archives).
class BusinessStatementsPage extends StatefulWidget {
  const BusinessStatementsPage({
    super.key,
    required this.controller,
  });

  final BusinessSuiteController controller;

  @override
  State<BusinessStatementsPage> createState() => _BusinessStatementsPageState();
}

class _BusinessStatementsPageState extends State<BusinessStatementsPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
  }

  void _cycleDateRange() {
    final currentFrom = widget.controller.statementFromDate;
    if (currentFrom == '01 Jul 2026') {
      widget.controller.setStatementDateRange(
        from: '01 Oct 2026',
        to: '26 Oct 2026',
      );
    } else {
      widget.controller.setStatementDateRange(
        from: '01 Jul 2026',
        to: '26 Oct 2026',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CpHeader(
                    title: 'Statements',
                    onBack: () {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      context.pop();
                    },
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Custom statement',
                    style: AppTypography.titleLarge,
                  ),
                  const SizedBox(height: 14),

                  // From / To Date Cards (`10:1388`)
                  Row(
                    children: [
                      Expanded(
                        child: _DateCard(
                          label: 'From',
                          value: c.statementFromDate,
                          onTap: _cycleDateRange,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateCard(
                          label: 'To',
                          value: c.statementToDate,
                          onTap: _cycleDateRange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Format Pills (`10:1375`)
                  Row(
                    children: [
                      for (int i = 0;
                          i < StatementExportFormat.values.length;
                          i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _FormatPill(
                          format: StatementExportFormat.values[i],
                          isActive: c.selectedStatementFormat ==
                              StatementExportFormat.values[i],
                          onTap: () => c.selectStatementFormat(
                            StatementExportFormat.values[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  CpButton(
                    key: const Key('biz_generate_statement_btn'),
                    label: 'Generate & email statement',
                    variant: CpButtonVariant.dark,
                    isLoading: c.isLoading,
                    onPressed: () async {
                      final message = await c.generateStatement();
                      if (message != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(message),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      }
                    },
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'MONTHLY STATEMENTS',
                    style: AppTypography.captionMedium.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 12),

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
                        for (int i = 0; i < c.monthlyStatements.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppColors.border),
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Downloading ${c.monthlyStatements[i].monthLabel} (${c.selectedStatementFormat.label})...',
                                    ),
                                    duration: const Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.canvas,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: CpIcon(
                                        CpIconName.file,
                                        size: 20,
                                        color: AppColors.brandNavy,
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
                                          c.monthlyStatements[i].monthLabel,
                                          style: AppTypography.labelMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${c.monthlyStatements[i].transactionCount} transactions',
                                          style: AppTypography.captionMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const CpIcon(
                                    CpIconName.download,
                                    size: 20,
                                    color: AppColors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.captionMedium),
              const SizedBox(height: 6),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.inputValue.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatPill extends StatelessWidget {
  const _FormatPill({
    required this.format,
    required this.isActive,
    required this.onTap,
  });

  final StatementExportFormat format;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('statement_format_${format.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: isActive ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          format.label,
          style: AppTypography.labelMedium.copyWith(
            color: isActive ? AppColors.surface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
