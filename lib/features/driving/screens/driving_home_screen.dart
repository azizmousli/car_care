import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

/// Écran d'entrée du module « Conduite et météo » (Tâche 6).
/// Placeholder : à remplacer par le vrai écran (liste du CRUD).
class DrivingHomeScreen extends StatelessWidget {
  const DrivingHomeScreen({super.key});

  static const routeName = '/conduite';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conduite et météo')),
      body: const Center(
        child: Text(
          'Module « Conduite et météo »\nà développer (Tâche 6)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
