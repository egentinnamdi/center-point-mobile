import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'core/di/service_locator.dart';
import 'core/network/auth_token_store.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/data/datasources/onboarding_remote_data_source.dart';

/// Root Center Point application widget owning the [ServiceLocator] lifecycle.
class CenterPointApp extends StatefulWidget {
  const CenterPointApp({
    super.key,
    this.useLiveBackend = false,
    this.apiBaseUrl,
    this.httpClient,
    this.tokenStore,
    this.prefillDemoInputs,
    this.useDeviceCamera,
    this.stubLatency = const Duration(milliseconds: 200),
    this.onboardingRemoteDataSource,
    this.initialLocation = AppRoutes.splash,
    this.splashAutoNavigateDelay = const Duration(milliseconds: 1800),
  });

  final bool useLiveBackend;
  final String? apiBaseUrl;
  final http.Client? httpClient;
  final AuthTokenStore? tokenStore;
  final bool? prefillDemoInputs;
  final bool? useDeviceCamera;
  final Duration stubLatency;
  final OnboardingRemoteDataSource? onboardingRemoteDataSource;
  final String initialLocation;
  final Duration splashAutoNavigateDelay;

  @override
  State<CenterPointApp> createState() => _CenterPointAppState();
}

class _CenterPointAppState extends State<CenterPointApp> {
  late final ServiceLocator _serviceLocator;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _serviceLocator = ServiceLocator(
      useLiveBackend: widget.useLiveBackend,
      apiBaseUrl: widget.apiBaseUrl,
      httpClient: widget.httpClient,
      tokenStore: widget.tokenStore,
      prefillDemoInputs: widget.prefillDemoInputs,
      useDeviceCamera: widget.useDeviceCamera,
      stubLatency: widget.stubLatency,
      onboardingRemoteDataSource: widget.onboardingRemoteDataSource,
    );
    _router = createAppRouter(
      serviceLocator: _serviceLocator,
      initialLocation: widget.initialLocation,
      splashAutoNavigateDelay: widget.splashAutoNavigateDelay,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _serviceLocator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Center Point',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
