import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/banking_models.dart';
import '../controllers/banking_controller.dart';

/// `APP-10` — Transaction Details & Shareable Receipt.
class TransactionDetailsPage extends StatelessWidget {
  const TransactionDetailsPage({
    super.key,
    required this.controller,
  });

  final BankingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tx = controller.selectedTransaction ??
            const BankingTransaction(
              id: 'tx_1',
              initials: 'CO',
              title: 'Chinedu Emeka Okafor',
              subtitle: 'Transfer · 2:41 PM',
              homeSubtitle: 'GTBank · Today, 2:41 PM',
              dateGroup: 'TODAY',
              amountFormatted: '-₦15,010',
              detailAmountFormatted: '-₦15,010.00',
              type: BankingTransactionType.transferOut,
              status: BankingTransactionStatus.successful,
              recipientName: 'Chinedu Emeka Okafor',
              bankName: 'GTBank',
              accountNumber: '0123456789',
              narration: 'For Saturday groceries',
              feeFormatted: '₦10.00',
              sessionId: '100004261026144112',
              reference: 'CP-2610-8812-4471',
              dateLabel: '26 Oct 2026, 2:41 PM',
            );

        final (Color bg, Color fg, CpIconName icon) =
            tx.status == BankingTransactionStatus.failedReversed
                ? (AppColors.dangerBg, AppColors.danger, CpIconName.alert)
                : switch (tx.type) {
                    BankingTransactionType.transferOut => (
                        AppColors.warmPeachTint,
                        AppColors.primaryOrange,
                        CpIconName.arrowUp,
                      ),
                    BankingTransactionType.transferIn => (
                        AppColors.successBg,
                        AppColors.success,
                        CpIconName.arrowDown,
                      ),
                    BankingTransactionType.airtime => (
                        AppColors.warningBg,
                        AppColors.warning,
                        CpIconName.phone,
                      ),
                    BankingTransactionType.data => (
                        AppColors.infoBg,
                        AppColors.info,
                        CpIconName.wifi,
                      ),
                    BankingTransactionType.electricity => (
                        AppColors.warningBg,
                        AppColors.warning,
                        CpIconName.bolt,
                      ),
                  };

        final badgeStatus = switch (tx.status) {
          BankingTransactionStatus.successful => CpBadgeStatus.success,
          BankingTransactionStatus.pending => CpBadgeStatus.pending,
          BankingTransactionStatus.failedReversed => CpBadgeStatus.failed,
        };
        final badgeLabel = switch (tx.status) {
          BankingTransactionStatus.successful => 'Successful',
          BankingTransactionStatus.pending => 'Pending',
          BankingTransactionStatus.failedReversed => 'Failed · reversed',
        };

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
                          title: 'Details',
                          onBack: () {
                            ScaffoldMessenger.of(context).clearSnackBars();
                            context.pop();
                          },
                        ),
                        const SizedBox(height: 16),

                        // Hero Amount & Status (`8:996`)
                        Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: bg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: CpIcon(icon, size: 26, color: fg),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                tx.detailAmountFormatted,
                                style: AppTypography.displayMedium,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CpStatusPill(
                              status: badgeStatus,
                              label: badgeLabel,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Receipt Card (`8:1031`)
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
                              _DetailRow(
                                label: 'Recipient',
                                value: tx.recipientName,
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(label: 'Bank', value: tx.bankName),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(
                                label: 'Account number',
                                value: tx.accountNumber,
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(
                                label: 'Narration',
                                value: tx.narration,
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(label: 'Fee', value: tx.feeFormatted),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(
                                label: 'Session ID',
                                value: tx.sessionId,
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(
                                label: 'Reference',
                                value: tx.reference,
                                trailing: GestureDetector(
                                  key: const Key('tx_detail_copy_ref'),
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: tx.reference),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Reference ${tx.reference} copied',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: CpIcon(
                                      CpIconName.copy,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 1, color: AppColors.border),
                              _DetailRow(label: 'Date', value: tx.dateLabel),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer Actions
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    children: [
                      CpButton(
                        label: 'Share receipt',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Center Point Receipt · ${tx.title} · ${tx.detailAmountFormatted} · Ref: ${tx.reference}',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Receipt summary copied to share'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      CpButton(
                        label: 'Report an issue',
                        variant: CpButtonVariant.ghost,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Dispute ticket opened for ${tx.reference}',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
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
          ?trailing,
        ],
      ),
    );
  }
}
