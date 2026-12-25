import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/driving/screens/driving_home_screen.dart';

/// Point d'entrée du module « Conduite et météo » (Tâche 6).
/// Ajoutez ici vos nouvelles routes ; ne touchez à aucun fichier hors de
/// `lib/features/driving/`.
final drivingModule = FeatureModule(
  id: 'driving',
  title: 'Conduite et météo',
  icon: Icons.speed_rounded,
  entryRoute: DrivingHomeScreen.routeName,
  routes: {
    DrivingHomeScreen.routeName: (context) => const DrivingHomeScreen(),
  },
);
