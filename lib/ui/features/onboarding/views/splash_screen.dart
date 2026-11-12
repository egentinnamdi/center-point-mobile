import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/center_point_logo.dart';

/// `ONB-01 — Splash` screen from Figma (`1:3`).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandNavy,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.go(AppRoutes.welcome),
          child: SizedBox.expand(
            child: Column(
              children: [
                const Spacer(flex: 3),
                const CenterPointLogo(
                  size: 84,
                  backgroundColor: AppColors.navyCard,
                  borderRadius: 24,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Center Point',
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Smart banking for every Nigerian',
                  style: TextStyle(
                    color: AppColors.textOnDarkMuted,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    children: [
                      TextButton(
                        onPressed: () => context.go(AppRoutes.welcome),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            color: AppColors.primaryOrange,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'CBN Licensed  •  NDIC Insured',
                        style: TextStyle(
                          color: AppColors.textOnDarkMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
