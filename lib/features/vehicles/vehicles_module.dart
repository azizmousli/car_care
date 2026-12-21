import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/vehicles/screens/vehicles_home_screen.dart';

/// Point d'entrée du module « Véhicules » (Tâche 2).
/// Ajoutez ici vos nouvelles routes ; ne touchez à aucun fichier hors de
/// `lib/features/vehicles/`.
final vehiclesModule = FeatureModule(
  id: 'vehicles',
  title: 'Véhicules',
  icon: Icons.directions_car_rounded,
  entryRoute: VehiclesHomeScreen.routeName,
  routes: {
    VehiclesHomeScreen.routeName: (context) => const VehiclesHomeScreen(),
  },
);
