import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<Diagnostic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final data = await DbHelper.instance.getAll();
    setState(() {
      _items = data;
      _loading = false;
    });
  }

  int _compter(bool Function(Diagnostic) test) => _items.where(test).length;

  Widget _carte(String titre, int valeur, IconData icone, Color couleur) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: couleur.withValues(alpha: .15),
          child: Icon(icone, color: couleur),
        ),
        title: Text(titre),
        trailing: Text(
          '$valeur',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actifs = _compter((d) => d.etat != 'resolu');
    final resolus = _compter((d) => d.etat == 'resolu');
    final urgents =
        _compter((d) => d.gravite == 'urgent' && d.etat != 'resolu');
    final surveiller =
        _compter((d) => d.gravite == 'a_surveiller' && d.etat != 'resolu');
    final infos =
        _compter((d) => d.gravite == 'information' && d.etat != 'resolu');

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _carte('Total des diagnostics', _items.length,
                    Icons.list_alt, Colors.indigo),
                _carte('Actifs', actifs, Icons.pending_actions, Colors.blue),
                _carte('Résolus', resolus, Icons.check_circle, Colors.green),
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 16, 12, 4),
                  child: Text('Actifs par gravité',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                _carte('Urgent', urgents, Icons.error, Colors.red),
                _carte('À surveiller', surveiller, Icons.warning_amber,
                    Colors.orange),
                _carte('Information', infos, Icons.info, Colors.green),
              ],
            ),
    );
  }
}