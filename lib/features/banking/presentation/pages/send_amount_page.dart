import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_numeric_keypad.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';
import '../widgets/confirm_transfer_pin_sheet.dart';

/// `APP-03` — Send Money (Enter Amount + Narration + Custom Keypad).
class SendAmountPage extends StatefulWidget {
  const SendAmountPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  State<SendAmountPage> createState() => _SendAmountPageState();
}

class _SendAmountPageState extends State<SendAmountPage> {
  late final TextEditingController _narrationController;

  @override
  void initState() {
    super.initState();
    _narrationController = TextEditingController(
      text: widget.controller.transferNarration,
    );
  }

  @override
  void dispose() {
    _narrationController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    final succeeded = await showConfirmTransferPinSheet(
      context,
      controller: widget.controller,
    );
    if (succeeded && mounted) {
      context.pushReplacement(AppRoutes.transferSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final formattedAmount = NairaFormatter.formatWholeNaira(
          c.transferAmountNaira,
        );
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CpHeader(
                          title: 'Enter amount',
                          onBack: () => context.pop(),
                        ),
                        const SizedBox(height: 14),

                        // Recipient Summary Card (`7:753`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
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
                                decoration: const BoxDecoration(
                                  color: AppColors.warmPeachTint,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    c.recipientInitials,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: AppColors.primaryOrange,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.recipientDisplayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${c.recipientShortBankName} · ${c.recipientAccountNumber}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.captionMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => context.pop(),
                                child: Text(
                                  'Change',
                                  style: AppTypography.captionMedium.copyWith(
                                    color: AppColors.primaryOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Big Amount Display (`7:739`)
                        Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formattedAmount,
                              key: const Key('send_amount_display'),
                              style: const TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                                letterSpacing: -0.8,
                                color: AppColors.brandNavy,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Balance: ${c.unmaskedFormattedBalance}',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Preset Amount Pills (`7:728`)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int i = 0;
                                  i < BankingCatalog.transferPresetAmounts.length;
                                  i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                _AmountPresetPill(
                                  amount:
                                      BankingCatalog.transferPresetAmounts[i],
                                  isSelected: c.transferAmountNaira ==
                                      BankingCatalog.transferPresetAmounts[i],
                                  onTap: () => c.setTransferPresetAmount(
                                    BankingCatalog.transferPresetAmounts[i],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Narration Input (`7:758`)
                        SizedBox(
                          height: 48,
                          child: TextField(
                            key: const Key('send_narration_input'),
                            controller: _narrationController,
                            onChanged: c.updateTransferNarration,
                            style: AppTypography.bodyMedium,
                            cursorColor: AppColors.primaryOrange,
                            decoration: const InputDecoration(
                              hintText: 'Add a narration (optional)',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: CpIcon(
                                  CpIconName.file,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              prefixIconConstraints: BoxConstraints(
                                minWidth: 42,
                                minHeight: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Custom Numeric Keypad (`7:759`)
                        CpNumericKeypad(
                          onDigitPressed: c.appendTransferAmountDigit,
                          onBackspacePressed: c.backspaceTransferAmount,
                          bottomLeftChild: const Center(
                            child: Text('.', style: AppTypography.keypadDigit),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: CpButton(
                    key: const Key('send_amount_continue_btn'),
                    label: 'Continue',
                    onPressed: c.canConfirmTransfer ? _onContinue : null,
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

class _AmountPresetPill extends StatelessWidget {
  const _AmountPresetPill({
    required this.amount,
    required this.isSelected,
    required this.onTap,
  });

  final int amount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.warmPeachTint : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
          ),
        ),
        child: Text(
          NairaFormatter.formatWholeNaira(amount),
          style: AppTypography.captionMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
