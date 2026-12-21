import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/fuel/screens/fuel_home_screen.dart';

/// Point d'entrée du module « Carburant et dépenses » (Tâche 4).
/// Ajoutez ici vos nouvelles routes ; ne touchez à aucun fichier hors de
/// `lib/features/fuel/`.
final fuelModule = FeatureModule(
  id: 'fuel',
  title: 'Carburant et dépenses',
  icon: Icons.local_gas_station_rounded,
  entryRoute: FuelHomeScreen.routeName,
  routes: {
    FuelHomeScreen.routeName: (context) => const FuelHomeScreen(),
  },
);
