import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';

/// All 44 stroke icons exported directly from Figma Design System (`1:2` / `2:2`).
enum CpIconName {
  alert('alert'),
  arrowDown('arrow_down'),
  arrowLeft('arrow_left'),
  arrowRight('arrow_right'),
  arrowUp('arrow_up'),
  ball('ball'),
  bell('bell'),
  bolt('bolt'),
  building('building'),
  camera('camera'),
  card('card'),
  chart('chart'),
  check('check'),
  chevron('chevron'),
  chevronDown('chevron_down'),
  copy('copy'),
  download('download'),
  eye('eye'),
  face('face'),
  file('file'),
  gear('gear'),
  globe('globe'),
  grid('grid'),
  headset('headset'),
  home('home'),
  link('link'),
  list('list'),
  lock('lock'),
  logout('logout'),
  more('more'),
  phone('phone'),
  plus('plus'),
  qr('qr'),
  receipt('receipt'),
  search('search'),
  shield('shield'),
  sliders('sliders'),
  star('star'),
  transfer('transfer'),
  tv('tv'),
  user('user'),
  users('users'),
  wifi('wifi'),
  x('x');

  const CpIconName(this.fileName);
  final String fileName;

  String get assetPath => 'assets/icons/$fileName.svg';
}

/// Renders an exact Center Point Design System (`1:2`) SVG icon.
class CpIcon extends StatelessWidget {
  const CpIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color = AppColors.textPrimary,
  });

  final CpIconName icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      icon.assetPath,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
