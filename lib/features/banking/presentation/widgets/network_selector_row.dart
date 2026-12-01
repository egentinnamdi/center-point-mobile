import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';

/// 4-column Nigerian telecom network picker (`MTN`, `Airtel`, `Glo`, `9mobile`)
/// shared across `APP-06` (Buy Airtime) and `APP-07` (Buy Data).
class NetworkSelectorRow extends StatelessWidget {
  const NetworkSelectorRow({
    super.key,
    required this.selectedNetwork,
    required this.onSelected,
  });

  final TelecomNetwork selectedNetwork;
  final ValueChanged<TelecomNetwork> onSelected;

  @override
  Widget build(BuildContext context) {
    final networks = BankingCatalog.telecomNetworks;
    return Row(
      children: [
        for (int i = 0; i < networks.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _NetworkTile(
              network: networks[i],
              isSelected: networks[i].id == selectedNetwork.id,
              onTap: () => onSelected(networks[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _NetworkTile extends StatelessWidget {
  const _NetworkTile({
    required this.network,
    required this.isSelected,
    required this.onTap,
  });

  final TelecomNetwork network;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('network_tile_${network.id}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.warmSurfaceTint : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Color(network.colorHex),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  network.shortCode,
                  style: AppTypography.inputValue.copyWith(
                    fontWeight: FontWeight.w500,
                    color: network.darkText
                        ? AppColors.textPrimary
                        : AppColors.surface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                network.name,
                maxLines: 1,
                style: AppTypography.captionMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
