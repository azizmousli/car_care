import 'package:flutter/widgets.dart';

import 'package:projet_flutter/app/modules.dart';
import 'package:projet_flutter/app/modules_screen.dart';

/// Toutes les routes nommées de l'application, assemblées depuis les modules.
final Map<String, WidgetBuilder> appRoutes = {
  for (final module in featureModules) ...module.routes,
  ModulesScreen.routeName: (context) => const ModulesScreen(),
};
