import 'package:flutter/material.dart';
import 'ui/core/routing/app_router.dart';
import 'ui/core/theme/app_theme.dart';

void main() {
  runApp(const CenterPointApp());
}

class CenterPointApp extends StatelessWidget {
  const CenterPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Center Point',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
