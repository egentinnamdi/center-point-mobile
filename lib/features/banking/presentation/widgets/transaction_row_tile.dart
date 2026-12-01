import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/banking_models.dart';

/// Reusable transaction row matching Figma `APP-01` & `APP-09`.
class TransactionRowTile extends StatelessWidget {
  const TransactionRowTile({
    super.key,
    required this.transaction,
    required this.onTap,
    this.useHomeSubtitle = false,
  });

  final BankingTransaction transaction;
  final VoidCallback onTap;
  final bool useHomeSubtitle;

  @override
  Widget build(BuildContext context) {
    final isFailed =
        transaction.status == BankingTransactionStatus.failedReversed;
    final amountColor = isFailed
        ? AppColors.danger
        : (transaction.isCredit ? AppColors.success : AppColors.textPrimary);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _buildLeadingBadge(isFailed),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    useHomeSubtitle
                        ? transaction.homeSubtitle
                        : transaction.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              transaction.amountFormatted,
              style: AppTypography.labelMedium.copyWith(color: amountColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadingBadge(bool isFailed) {
    if (isFailed) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.dangerBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CpIcon(
            CpIconName.alert,
            size: 20,
            color: AppColors.danger,
          ),
        ),
      );
    }

    if (transaction.type == BankingTransactionType.transferOut &&
        transaction.initials != null &&
        transaction.initials!.isNotEmpty) {
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.warmPeachTint,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            transaction.initials!,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.primaryOrange,
            ),
          ),
        ),
      );
    }

    final (Color bg, Color fg, CpIconName icon) = switch (transaction.type) {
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
      BankingTransactionType.electricity => (
          AppColors.warningBg,
          AppColors.warning,
          CpIconName.bolt,
        ),
      BankingTransactionType.data => (
          AppColors.infoBg,
          AppColors.info,
          CpIconName.wifi,
        ),
      BankingTransactionType.transferOut => (
          AppColors.warmPeachTint,
          AppColors.primaryOrange,
          CpIconName.arrowUp,
        ),
    };

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: CpIcon(icon, size: 20, color: fg),
      ),
    );
  }
}

/// Reusable animated orange pill switch matching Figma `APP-05` & `APP-14`.
class CpSwitchPill extends StatelessWidget {
  const CpSwitchPill({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? AppColors.primaryOrange : AppColors.border,
          borderRadius: BorderRadius.circular(13),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
