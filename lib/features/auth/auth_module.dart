import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/auth/screens/forgot_password_screen.dart';
import 'package:projet_flutter/features/auth/screens/login_screen.dart';
import 'package:projet_flutter/features/auth/screens/onboarding_screen.dart';
import 'package:projet_flutter/features/auth/screens/signup_screen.dart';

/// Point d'entrée du module « Utilisateur » (tâche 1).
final authModule = FeatureModule(
  id: 'auth',
  title: 'Utilisateur',
  icon: Icons.person_rounded,
  entryRoute: OnboardingScreen.routeName,
  routes: {
    OnboardingScreen.routeName: (context) => const OnboardingScreen(),
    LoginScreen.routeName: (context) => const LoginScreen(),
    SignupScreen.routeName: (context) => const SignupScreen(),
    ForgotPasswordScreen.routeName: (context) => const ForgotPasswordScreen(),
  },
);
