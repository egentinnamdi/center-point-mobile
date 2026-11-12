import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Center Point brand icon — rounded navy container with white 'C' arc and orange center dot.
class CenterPointLogo extends StatelessWidget {
  const CenterPointLogo({
    super.key,
    this.size = 64,
    this.backgroundColor = AppColors.navyCard,
    this.borderRadius = 18,
  });

  final double size;
  final Color backgroundColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: CustomPaint(
        painter: _CenterPointMarkPainter(),
      ),
    );
  }
}

class _CenterPointMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final arcRadius = size.width * 0.27;
    final strokeWidth = size.width * 0.095;

    final arcPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw open 'C' arc from ~45 deg to ~315 deg
    const startAngle = math.pi * 0.25;
    const sweepAngle = math.pi * 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: arcRadius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    // Draw center orange dot
    final dotPaint = Paint()
      ..color = AppColors.primaryOrange
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.09, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
