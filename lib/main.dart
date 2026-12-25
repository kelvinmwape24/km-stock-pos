import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'presentation/screens/splash_screen.dart';

void main() {
  runApp(const ProviderScope(child: KMStockApp()));
}

class KMStockApp extends StatelessWidget {
  const KMStockApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
