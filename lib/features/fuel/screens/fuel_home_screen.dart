import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

/// Écran d'entrée du module « Carburant et dépenses » (Tâche 4).
/// Placeholder : à remplacer par le vrai écran (liste du CRUD).
class FuelHomeScreen extends StatelessWidget {
  const FuelHomeScreen({super.key});

  static const routeName = '/carburant';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carburant et dépenses')),
      body: const Center(
        child: Text(
          'Module « Carburant et dépenses »\nà développer (Tâche 4)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
