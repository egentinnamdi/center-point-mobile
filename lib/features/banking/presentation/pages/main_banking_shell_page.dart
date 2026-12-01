import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cp_bottom_tab_bar.dart';

/// Persistent 5-tab navigation shell (`Home`, `Payments`, `History`, `Cards`, `Profile`)
/// backed by GoRouter's [StatefulShellRoute.indexedStack].
class MainBankingShellPage extends StatelessWidget {
  const MainBankingShellPage({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onTabTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: navigationShell,
      bottomNavigationBar: CpBottomTabBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
