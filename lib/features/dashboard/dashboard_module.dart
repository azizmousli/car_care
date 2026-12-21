import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/dashboard/screens/home_screen.dart';

/// Point d'entrée de l'accueil / tableau de bord (tâche 1, 2e phase).
final dashboardModule = FeatureModule(
  id: 'dashboard',
  title: 'Accueil et tableau de bord',
  icon: Icons.dashboard_rounded,
  entryRoute: HomeScreen.routeName,
  routes: {
    HomeScreen.routeName: (context) => const HomeScreen(),
  },
);
