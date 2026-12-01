import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/center_point_logo.dart';
import '../../../../core/widgets/cp_icon.dart';

/// Warm peach illustration card (`3:35`) on `ONB-02` with `[6, 8]` dashed orbit ring
/// and floating transaction preview chips.
class WelcomeIllustrationCard extends StatelessWidget {
  const WelcomeIllustrationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 260),
      decoration: BoxDecoration(
        color: AppColors.warmPeachTint,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ringDiameter = math.min(
            300.0,
            math.min(constraints.maxWidth - 42, constraints.maxHeight - 40),
          );
          final markSize = (ringDiameter * (160 / 300)).clamp(112.0, 160.0);

          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(ringDiameter),
                painter: _DashedOrbitRingPainter(),
              ),
              CenterPointLogo(
                variant: CpLogoVariant.mark,
                width: markSize,
                height: markSize,
              ),
              const Positioned(
                left: 20,
                top: 40,
                child: _TransactionFloatingChip(
                  iconBg: AppColors.successBg,
                  icon: CpIconName.arrowDown,
                  iconColor: AppColors.success,
                  title: 'Received',
                  subtitle: '₦25,000.00',
                ),
              ),
              const Positioned(
                right: 24,
                bottom: 34,
                child: _TransactionFloatingChip(
                  iconBg: AppColors.warmPeachTint,
                  icon: CpIconName.phone,
                  iconColor: AppColors.primaryOrange,
                  title: 'MTN Airtime',
                  subtitle: '₦1,000 · Done',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TransactionFloatingChip extends StatelessWidget {
  const _TransactionFloatingChip({
    required this.iconBg,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final Color iconBg;
  final CpIconName icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: CpIcon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.captionMedium),
              Text(subtitle, style: AppTypography.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashedOrbitRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = (math.min(size.width, size.height) / 2) - 1;
    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = AppColors.primaryOrange.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const dashLength = 6.0;
    const gapLength = 8.0;
    final circumference = 2 * math.pi * radius;
    final totalSegments = (circumference / (dashLength + gapLength)).floor();
    if (totalSegments <= 0) return;

    final sweepPerDash = (dashLength / circumference) * 2 * math.pi;
    final stepAngle = (2 * math.pi) / totalSegments;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (int i = 0; i < totalSegments; i++) {
      canvas.drawArc(rect, i * stepAngle, sweepPerDash, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
