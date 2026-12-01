import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cp_icon.dart';

/// 5-tab navigation bar (`2:386`) from Figma (`1:2`): Home, Payments, History, Cards, Profile.
class CpBottomTabBar extends StatelessWidget {
  const CpBottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<(CpIconName, String)> _tabs = [
    (CpIconName.home, 'Home'),
    (CpIconName.transfer, 'Payments'),
    (CpIconName.list, 'History'),
    (CpIconName.card, 'Cards'),
    (CpIconName.user, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 8, left: 12, right: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < _tabs.length; i++)
                _TabItem(
                  icon: _tabs[i].$1,
                  label: _tabs[i].$2,
                  isActive: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final CpIconName icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CpIcon(
              icon,
              size: 24,
              color: isActive ? AppColors.primaryOrange : AppColors.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.captionMedium.copyWith(
                color: isActive ? AppColors.brandNavy : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
