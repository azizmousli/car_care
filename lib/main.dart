import 'package:flutter/material.dart';

import 'package:projet_flutter/app/app.dart';
import 'package:projet_flutter/core/database/app_database.dart';
import 'package:projet_flutter/core/database/dev_seed.dart';

// Les tests importent `CarCareApp` depuis ce fichier.
export 'package:projet_flutter/app/app.dart' show CarCareApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mode DEV (`--dart-define=SEED_DEV_DATA=true`) : crée l'utilisateur et le
  // véhicule de test dès le démarrage, avant d'ouvrir un module.
  if (DevSeed.enabled) {
    await AppDatabase.instance;
  }
  runApp(const CarCareApp());
}
