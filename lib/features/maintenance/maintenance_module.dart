import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/maintenance/screens/maintenance_home_screen.dart';

/// Point d'entrée du module « Maintenance » (Tâche 3).
/// Ajoutez ici vos nouvelles routes ; ne touchez à aucun fichier hors de
/// `lib/features/maintenance/`.
final maintenanceModule = FeatureModule(
  id: 'maintenance',
  title: 'Maintenance',
  icon: Icons.build_rounded,
  entryRoute: MaintenanceHomeScreen.routeName,
  routes: {
    MaintenanceHomeScreen.routeName: (context) => const MaintenanceHomeScreen(),
  },
);
