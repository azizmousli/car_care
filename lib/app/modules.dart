import 'package:projet_flutter/core/module/feature_module.dart';
import 'package:projet_flutter/features/auth/auth_module.dart';
import 'package:projet_flutter/features/dashboard/dashboard_module.dart';
import 'package:projet_flutter/features/driving/driving_module.dart';
import 'package:projet_flutter/features/fuel/fuel_module.dart';
import 'package:projet_flutter/features/maintenance/maintenance_module.dart';
import 'package:projet_flutter/features/maps/maps_module.dart';
import 'package:projet_flutter/features/vehicles/vehicles_module.dart';

/// Liste de tous les modules. Fichier figé : les 7 modules sont déjà branchés,
/// chaque membre complète son propre module sans modifier ce fichier.
final List<FeatureModule> featureModules = [
  authModule,
  dashboardModule,
  vehiclesModule,
  maintenanceModule,
  fuelModule,
  mapsModule,
  drivingModule,
];
