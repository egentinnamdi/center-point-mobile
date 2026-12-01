import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// All 4 Center Point logo variants from Figma Design System (`1:2` / `2:217`).
enum CpLogoVariant {
  horizontal('assets/logos/logo_horizontal.svg', 289.4 / 50.0),
  horizontalWhite('assets/logos/logo_horizontal_white.svg', 289.4 / 50.0),
  appIcon('assets/logos/logo_app_icon.svg', 1.0),
  mark('assets/logos/logo_mark.svg', 1.0);

  const CpLogoVariant(this.assetPath, this.aspectRatio);
  final String assetPath;
  final double aspectRatio;
}

/// Renders an exact Center Point brand logo SVG from Figma (`1:2`).
class CenterPointLogo extends StatelessWidget {
  const CenterPointLogo({
    super.key,
    this.variant = CpLogoVariant.appIcon,
    this.height = 40,
    this.width,
  });

  final CpLogoVariant variant;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = width ?? (height * variant.aspectRatio);
    return SvgPicture.asset(
      variant.assetPath,
      width: resolvedWidth,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
