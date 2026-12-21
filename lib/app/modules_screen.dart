import 'package:flutter/material.dart';

import 'package:projet_flutter/app/modules.dart';
import 'package:projet_flutter/core/theme/app_colors.dart';

/// Menu de développement : ouvre n'importe quel module sans passer par la
/// connexion. Lancez l'app avec `--dart-define=START_ROUTE=/modules`
/// (configuration « Dev » de `.vscode/launch.json`).
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  static const routeName = '/modules';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modules (développement)')),
      body: ListView.separated(
        itemCount: featureModules.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final module = featureModules[index];
          return ListTile(
            leading: Icon(module.icon, color: AppColors.blue),
            title: Text(module.title),
            subtitle: Text(module.entryRoute),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).pushNamed(module.entryRoute),
          );
        },
      ),
    );
  }
}
