import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';
import '../widgets/transaction_row_tile.dart';

/// `APP-05` — Transfer Successful Receipt Screen.
class TransferSuccessPage extends StatelessWidget {
  const TransferSuccessPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final receipt = controller.lastTransferReceipt;
        if (receipt == null) {
          return Scaffold(
            backgroundColor: AppColors.canvas,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No transfer receipt available.',
                        style: AppTypography.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      CpButton(
                        label: 'Back to Home',
                        onPressed: () => context.go(AppRoutes.appHome),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Success Icon Badge (`7:873`)
                        Center(
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: const BoxDecoration(
                              color: AppColors.successBg,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: CpIcon(
                                    CpIconName.check,
                                    size: 34,
                                    color: AppColors.surface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          '${NairaFormatter.formatWholeNaira(receipt.amountNaira)} sent!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            height: 44 / 36,
                            letterSpacing: -0.7,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${receipt.recipientFirstName} will receive it in seconds.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyLarge,
                        ),
                        const SizedBox(height: 20),

                        // Receipt Card (`7:889`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              _ReceiptLine(
                                label: 'Recipient',
                                value: receipt.recipientFullName,
                              ),
                              _ReceiptLine(
                                label: 'Bank',
                                value:
                                    '${receipt.bankName} · ${receipt.accountNumber}',
                              ),
                              _ReceiptLine(
                                label: 'Narration',
                                value: receipt.narration,
                              ),
                              _ReceiptLine(
                                label: 'Reference',
                                value: receipt.reference,
                              ),
                              _ReceiptLine(
                                label: 'Date',
                                value: receipt.dateLabel,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Save Beneficiary Toggle (`7:893`)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Save ${receipt.recipientFirstName} as beneficiary',
                                  style: AppTypography.labelMedium,
                                ),
                              ),
                              const SizedBox(width: 12),
                              CpSwitchPill(
                                value: controller.saveAsBeneficiary,
                                onChanged: controller.toggleSaveBeneficiary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer Buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    children: [
                      CpButton(
                        label: 'Share receipt',
                        variant: CpButtonVariant.secondary,
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Center Point Transfer Receipt · ${NairaFormatter.formatWholeNaira(receipt.amountNaira)} to ${receipt.recipientFullName} (${receipt.reference})',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Transfer receipt copied to share'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      CpButton(
                        key: const Key('transfer_success_done_btn'),
                        label: 'Done',
                        onPressed: () => context.go(AppRoutes.appHome),
                      ),
                    ],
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

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
