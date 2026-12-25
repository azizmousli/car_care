import 'package:flutter/material.dart';

import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/maps/screens/maps_home_screen.dart';

/// Point d'entrée du module « Garages et carte » (Tâche 5).
/// Ajoutez ici vos nouvelles routes ; ne touchez à aucun fichier hors de
/// `lib/features/maps/`.
final mapsModule = FeatureModule(
  id: 'maps',
  title: 'Garages et carte',
  icon: Icons.map_rounded,
  entryRoute: MapsHomeScreen.routeName,
  routes: {
    MapsHomeScreen.routeName: (context) => const MapsHomeScreen(),
  },
);
