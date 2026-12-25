import 'package:flutter/material.dart';

import '../models/depense.dart';

class ResumeCategories extends StatelessWidget {
  const ResumeCategories({super.key, required this.depenses});

  final List<Depense> depenses;

  @override
  Widget build(BuildContext context) {
    if (depenses.isEmpty) return const SizedBox.shrink();

    // total de chaque catégorie, de la plus grande à la plus petite
    final totaux = <String, double>{};
    for (final d in depenses) {
      totaux[d.categorie] = (totaux[d.categorie] ?? 0) + d.montant;
    }
    final entrees = totaux.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = totalDepenses(depenses);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ExpansionTile(
        leading: const Icon(Icons.bar_chart),
        title: const Text('Résumé par catégorie'),
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  for (final e in entrees) ...[
                    Row(
                      children: [
                        Text(e.key),
                        const Spacer(),
                        Text(
                          '${e.value.toStringAsFixed(3)} DT '
                          '(${(e.value / total * 100).round()} %)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: e.value / total,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}