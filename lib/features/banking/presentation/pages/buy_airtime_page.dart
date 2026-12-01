import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';
import '../widgets/network_selector_row.dart';

/// `APP-06` — Buy Airtime with 2% Cashback Banner.
class BuyAirtimePage extends StatefulWidget {
  const BuyAirtimePage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<BuyAirtimePage> createState() => _BuyAirtimePageState();
}

class _BuyAirtimePageState extends State<BuyAirtimePage> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    widget.controller.ensureLoaded();
    _phoneController = TextEditingController(
      text: widget.controller.airtimePhone,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onBuyAirtime() async {
    final tx = await widget.controller.submitAirtimePurchase();
    if (tx != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${tx.title} (${tx.amountFormatted}) purchased — 2% cashback credited!',
          ),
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
        const amounts = BankingCatalog.airtimeAmounts;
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
                          title: 'Airtime',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 14),

                        Text('Select network', style: AppTypography.labelMedium),
                        const SizedBox(height: 12),
                        NetworkSelectorRow(
                          selectedNetwork: c.airtimeNetwork,
                          onSelected: c.selectAirtimeNetwork,
                        ),
                        const SizedBox(height: 16),

                        CpTextField(
                          label: 'Phone number',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          hintText: '0803 456 7890',
                          onChanged: c.updateAirtimePhone,
                          suffix: const Padding(
                            padding: EdgeInsets.all(14),
                            child: CpIcon(
                              CpIconName.user,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text('Choose amount', style: AppTypography.labelMedium),
                        const SizedBox(height: 12),

                        // 3x2 Amount Grid (`8:699`)
                        _AmountGridRow(
                          amounts: amounts.sublist(0, 3),
                          selectedAmount: c.airtimeAmount,
                          onSelect: c.selectAirtimeAmount,
                        ),
                        const SizedBox(height: 10),
                        _AmountGridRow(
                          amounts: amounts.sublist(3, 6),
                          selectedAmount: c.airtimeAmount,
                          onSelect: c.selectAirtimeAmount,
                        ),
                        const SizedBox(height: 16),

                        // 2% Cashback Banner (`8:673`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const CpIcon(
                                CpIconName.star,
                                size: 18,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Earn 2% cashback on every airtime purchase',
                                  style: AppTypography.captionMedium.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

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
                    key: const Key('buy_airtime_submit_btn'),
                    label:
                        'Buy ${NairaFormatter.formatWholeNaira(c.airtimeAmount)} airtime',
                    isLoading: c.isLoading,
                    onPressed: _onBuyAirtime,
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

class _AmountGridRow extends StatelessWidget {
  const _AmountGridRow({
    required this.amounts,
    required this.selectedAmount,
    required this.onSelect,
  });

  final List<int> amounts;
  final int selectedAmount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < amounts.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _AirtimeAmountTile(
              amount: amounts[i],
              isSelected: amounts[i] == selectedAmount,
              onTap: () => onSelect(amounts[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _AirtimeAmountTile extends StatelessWidget {
  const _AirtimeAmountTile({
    required this.amount,
    required this.isSelected,
    required this.onTap,
  });

  final int amount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final formatted = NairaFormatter.formatWholeNaira(amount);
    return GestureDetector(
      key: Key('airtime_amount_$amount'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.warmPeachTint : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatted,
                style: AppTypography.inputValue.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Pay $formatted',
                style: AppTypography.captionMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
