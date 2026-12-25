import 'package:flutter/widgets.dart';

/// Décrit un module de l'application (un membre = un module).
///
/// Chaque module expose un seul objet `FeatureModule` dans son fichier
/// `<module>_module.dart`. L'application n'a besoin de connaître que cet objet.
class FeatureModule {
  const FeatureModule({
    required this.id,
    required this.title,
    required this.icon,
    required this.entryRoute,
    required this.routes,
  });

  /// Identifiant court, ex. `driving`.
  final String id;

  /// Nom affiché dans le menu des modules.
  final String title;

  final IconData icon;

  /// Route de l'écran d'entrée du module (doit exister dans [routes]).
  final String entryRoute;

  /// Toutes les routes nommées du module.
  final Map<String, WidgetBuilder> routes;
}
