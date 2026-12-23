import 'package:flutter/material.dart';

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

IconData iconForType(String type) {
  switch (type) {
    case 'Vidange':
      return Icons.oil_barrel;
    case 'Pneus':
      return Icons.tire_repair;
    case 'Freins':
      return Icons.car_repair;
    case 'Batterie':
      return Icons.battery_charging_full;
    case 'Filtres':
      return Icons.filter_alt;
    case 'Distribution':
      return Icons.settings;
    case 'Contrôle':
      return Icons.fact_check;
    default:
      return Icons.build;
  }
}
