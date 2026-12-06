import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/center_point_logo.dart';
import '../controllers/onboarding_controller.dart';

/// `ONB-01 · Splash` (`3:20`) — Presentation page.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.controller,
    this.autoNavigateDelay = const Duration(milliseconds: 1800),
  });

  final OnboardingController controller;
  final Duration autoNavigateDelay;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  Timer? _navTimer;
  Future<bool>? _sessionCheckFuture;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
    _bootstrapSession();
  }

  Future<void> _bootstrapSession() async {
    final hasSessionFuture = widget.controller.checkExistingSession();
    _sessionCheckFuture = hasSessionFuture;
    if (widget.autoNavigateDelay > Duration.zero) {
      _navTimer = Timer(widget.autoNavigateDelay, () async {
        final hasSession = await hasSessionFuture;
        if (!mounted || _navigated) return;
        _goNext(hasSession: hasSession);
      });
    }
  }

  Future<void> _handleTap() async {
    if (_navigated || !mounted) return;
    final hasSession = await (_sessionCheckFuture ?? Future.value(false));
    if (!mounted || _navigated) return;
    _goNext(hasSession: hasSession);
  }

  void _goNext({bool hasSession = false}) {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    if (!hasSession) {
      context.go(AppRoutes.welcome);
      return;
    }
    if (widget.controller.lastSessionPndActive) {
      context.go(AppRoutes.pndHomeRestricted);
      return;
    }
    context.go(
      widget.controller.lastSessionIsBusiness
          ? AppRoutes.bizHome
          : AppRoutes.appHome,
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.brandNavy,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(_handleTap()),
          child: SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CenterPointLogo(
                          variant: CpLogoVariant.horizontalWhite,
                          width: 231.5,
                          height: 40,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your money, at the centre.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.warmPeachTint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
