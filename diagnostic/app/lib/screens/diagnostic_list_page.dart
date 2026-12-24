import 'dart:io';
import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';
import '../services/backup_manager.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'diagnostic_detail_page.dart';
import 'diagnostic_form_page.dart';

Color couleurGravite(String g) {
  switch (g) {
    case 'urgent':
      return Neon.pink;
    case 'a_surveiller':
      return Neon.orange;
    default:
      return Neon.green;
  }
}

class DiagnosticListPage extends StatefulWidget {
  const DiagnosticListPage({super.key});

  @override
  State<DiagnosticListPage> createState() => _DiagnosticListPageState();
}

class _DiagnosticListPageState extends State<DiagnosticListPage> {
  String? _gravite;
  String? _etat;
  late Future<List<Diagnostic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = DbHelper.instance.getAll(gravite: _gravite, etat: _etat);
  }

  // Simple rechargement (filtres)
  void _reload() => setState(_load);

  // Rechargement + mise à jour des rappels (après création/modif/suppression)
  void _refresh() {
    setState(_load);
    ReminderService.instance.rescheduleAll().catchError((_) {});
  }

  void _msg(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _exporter() async {
    try {
      final ok = await BackupManager.exporter();
      if (!ok) _msg('Aucun diagnostic à exporter.');
    } catch (e) {
      _msg('Erreur export : $e');
    }
  }

  Future<void> _restaurer() async {
    try {
      final r = await BackupManager.restaurer();
      if (r != null) {
        _msg(r);
        _refresh();
      }
    } catch (e) {
      _msg('Erreur restauration : $e');
    }
  }

  Future<void> _confirmDelete(Diagnostic d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer ce diagnostic ?'),
        content: const Text('La photo associée sera aussi supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (d.photoPath != null) {
      final f = File(d.photoPath!);
      if (await f.exists()) await f.delete();
    }
    await DbHelper.instance.delete(d.id!);
    await ReminderService.instance.cancel(d.id!).catchError((_) {});
    if (mounted) _refresh();
  }

  Widget _chip(String label, bool selected, ValueChanged<bool> onSel) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes diagnostics'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.save_alt),
            tooltip: 'Sauvegarde',
            onSelected: (v) {
              if (v == 'export') _exporter();
              if (v == 'import') _restaurer();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'export',
                child: Text('Exporter mes diagnostics'),
              ),
              PopupMenuItem(
                value: 'import',
                child: Text('Restaurer depuis un fichier'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Nouveau'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DiagnosticFormPage()),
          );
          _refresh();
        },
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final g in ['urgent', 'a_surveiller', 'information'])
                  _chip(g.replaceAll('_', ' '), _gravite == g, (s) {
                    _gravite = s ? g : null;
                    _reload();
                  }),
                for (final e in ['actif', 'resolu'])
                  _chip(e, _etat == e, (s) {
                    _etat = s ? e : null;
                    _reload();
                  }),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Diagnostic>>(
              future: _future,
              builder: (c, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Erreur : ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const Center(
                    child: Text('Aucun diagnostic',
                        style: TextStyle(color: Neon.dim)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final d = list[i];
                    final couleur = couleurGravite(d.gravite);
                    final aPhoto = d.photoPath != null &&
                        File(d.photoPath!).existsSync();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        glow: couleur,
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          leading: aPhoto
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(d.photoPath!),
                                    width: 52,
                                    height: 52,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(Icons.warning_amber_rounded,
                                  color: couleur, size: 38),
                          title: Text(
                            d.voyant,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          subtitle: Text(
                            '${d.date.substring(0, 10)} • ${d.kilometrage} km • ${d.etat}',
                            style: const TextStyle(color: Neon.dim),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: couleur,
                            onPressed: () => _confirmDelete(d),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DiagnosticDetailPage(diagnostic: d),
                              ),
                            );
                            _refresh();
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}