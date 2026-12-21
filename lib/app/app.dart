import 'package:flutter/material.dart';

import 'package:projet_flutter/app/routes.dart';
import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/auth/screens/onboarding_screen.dart';

/// Route de départ. Par défaut : l'introduction. En développement :
/// `--dart-define=START_ROUTE=/modules` pour ouvrir le menu des modules.
const _startRoute = String.fromEnvironment(
  'START_ROUTE',
  defaultValue: OnboardingScreen.routeName,
);

class CarCareApp extends StatelessWidget {
  const CarCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Care',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue),
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: _startRoute,
      routes: appRoutes,
    );
  }
}
