import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

/// Écran d'entrée du module « Garages et carte » (Tâche 5).
/// Placeholder : à remplacer par le vrai écran (liste du CRUD).
class MapsHomeScreen extends StatelessWidget {
  const MapsHomeScreen({super.key});

  static const routeName = '/carte';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Garages et carte')),
      body: const Center(
        child: Text(
          'Module « Garages et carte »\nà développer (Tâche 5)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
