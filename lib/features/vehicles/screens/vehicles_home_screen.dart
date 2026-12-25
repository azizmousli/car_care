import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

/// Écran d'entrée du module « Véhicules » (Tâche 2).
/// Placeholder : à remplacer par le vrai écran (liste du CRUD).
class VehiclesHomeScreen extends StatelessWidget {
  const VehiclesHomeScreen({super.key});

  static const routeName = '/vehicules';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Véhicules')),
      body: const Center(
        child: Text(
          'Module « Véhicules »\nà développer (Tâche 2)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
