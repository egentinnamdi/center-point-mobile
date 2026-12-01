import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';
import '../widgets/network_selector_row.dart';

/// `APP-07` — Buy Data Bundles (Network + Category Tabs + 3x2 Plan Cards).
class BuyDataPage extends StatefulWidget {
  const BuyDataPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<BuyDataPage> createState() => _BuyDataPageState();
}

class _BuyDataPageState extends State<BuyDataPage> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
    _phoneController = TextEditingController(
      text: widget.controller.dataPhone,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onBuyData() async {
    final tx = await widget.controller.submitDataPurchase();
    if (tx != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tx.title} activated!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pushReplacement(AppRoutes.transactionDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final plans = c.filteredDataPlans;
        final firstRow = plans.take(3).toList();
        final secondRow = plans.skip(3).take(3).toList();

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
                          title: 'Data bundles',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 14),

                        NetworkSelectorRow(
                          selectedNetwork: c.dataNetwork,
                          onSelected: c.selectDataNetwork,
                        ),
                        const SizedBox(height: 16),

                        CpTextField(
                          label: 'Phone number',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          hintText: '0802 118 4490',
                          onChanged: c.updateDataPhone,
                        ),
                        const SizedBox(height: 16),

                        // Category Filter Pills (`8:720`)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int i = 0;
                                  i < BankingCatalog.dataCategories.length;
                                  i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                _CategoryPill(
                                  label: BankingCatalog.dataCategories[i],
                                  isActive: c.dataCategory ==
                                      BankingCatalog.dataCategories[i],
                                  onTap: () => c.selectDataCategory(
                                    BankingCatalog.dataCategories[i],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 3x2 Data Plan Cards (`8:780`)
                        if (firstRow.isNotEmpty)
                          _DataPlanRow(
                            plans: firstRow,
                            selectedPlanId: c.selectedDataPlan.id,
                            onSelect: c.selectDataPlan,
                          ),
                        if (secondRow.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _DataPlanRow(
                            plans: secondRow,
                            selectedPlanId: c.selectedDataPlan.id,
                            onSelect: c.selectDataPlan,
                          ),
                        ],

                        if (c.errorMessage != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            c.errorMessage!,
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: CpButton(
                    key: const Key('buy_data_submit_btn'),
                    label:
                        'Buy ${c.selectedDataPlan.sizeLabel} for ${NairaFormatter.formatWholeNaira(c.selectedDataPlan.priceNaira)}',
                    isLoading: c.isLoading,
                    onPressed: _onBuyData,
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

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('data_category_$label'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: isActive ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isActive ? AppColors.surface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _DataPlanRow extends StatelessWidget {
  const _DataPlanRow({
    required this.plans,
    required this.selectedPlanId,
    required this.onSelect,
  });

  final List<DataBundlePlan> plans;
  final String selectedPlanId;
  final ValueChanged<DataBundlePlan> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < plans.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _DataPlanTile(
              plan: plans[i],
              isSelected: plans[i].id == selectedPlanId,
              onTap: () => onSelect(plans[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _DataPlanTile extends StatelessWidget {
  const _DataPlanTile({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  final DataBundlePlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('data_plan_${plan.id}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                plan.sizeLabel,
                style: AppTypography.keypadDigit.copyWith(
                  color: isSelected ? AppColors.surface : AppColors.brandNavy,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                plan.validityLabel,
                style: AppTypography.captionMedium.copyWith(
                  color: isSelected
                      ? AppColors.textOnDarkSubtle
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                NairaFormatter.formatWholeNaira(plan.priceNaira),
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? AppColors.primaryOrange
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
