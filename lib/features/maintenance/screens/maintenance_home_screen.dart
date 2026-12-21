import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';

/// Écran d'entrée du module « Maintenance » (Tâche 3).
/// Placeholder : à remplacer par le vrai écran (liste du CRUD).
class MaintenanceHomeScreen extends StatelessWidget {
  const MaintenanceHomeScreen({super.key});

  static const routeName = '/maintenance';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance')),
      body: const Center(
        child: Text(
          'Module « Maintenance »\nà développer (Tâche 3)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ),
    );
  }
}
