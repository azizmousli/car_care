import 'dart:io';
import 'package:flutter/material.dart';
import '../models/diagnostic.dart';
import '../services/pdf_report.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'diagnostic_form_page.dart';
import 'diagnostic_list_page.dart' show couleurGravite;

class DiagnosticDetailPage extends StatelessWidget {
  final Diagnostic diagnostic;
  const DiagnosticDetailPage({super.key, required this.diagnostic});

  void _msg(BuildContext context, String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  String _deux(int n) => n.toString().padLeft(2, '0');

  String _formater(DateTime d) =>
      '${_deux(d.day)}/${_deux(d.month)}/${d.year} à ${_deux(d.hour)}h${_deux(d.minute)}';

  String _jour(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? iso : '${_deux(d.day)}/${_deux(d.month)}/${d.year}';
  }

  Future<void> _tester(BuildContext context) async {
    try {
      await ReminderService.instance.showTest(diagnostic);
      if (context.mounted) _msg(context, 'Notification de test envoyée.');
    } catch (e) {
      if (context.mounted) _msg(context, 'Erreur notification : $e');
    }
  }

  Future<void> _programmer(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
      helpText: 'Date du rappel',
    );
    if (date == null || !context.mounted) return;

    final heure = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Heure du rappel',
    );
    if (heure == null || !context.mounted) return;

    final quand = DateTime(
      date.year,
      date.month,
      date.day,
      heure.hour,
      heure.minute,
    );

    try {
      final ok = await ReminderService.instance.scheduleAt(diagnostic, quand);
      if (!context.mounted) return;
      if (ok) {
        _msg(context, 'Rappel programmé le ${_formater(quand)}.');
      } else {
        _msg(context, 'Choisissez une date et une heure dans le futur.');
      }
    } catch (e) {
      if (context.mounted) _msg(context, 'Erreur rappel : $e');
    }
  }

  Future<void> _annuler(BuildContext context) async {
    try {
      if (diagnostic.id != null) {
        await ReminderService.instance.cancel(diagnostic.id!);
      }
      if (context.mounted) _msg(context, 'Rappel annulé.');
    } catch (e) {
      if (context.mounted) _msg(context, 'Erreur : $e');
    }
  }

  Future<void> _pdf(BuildContext context) async {
    try {
      await PdfReport.partager(diagnostic);
    } catch (e) {
      if (context.mounted) _msg(context, 'Erreur PDF : $e');
    }
  }

  Future<void> _modifier(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiagnosticFormPage(diagnostic: diagnostic),
      ),
    );
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final d = diagnostic;
    final couleur = couleurGravite(d.gravite);
    final aPhoto = d.photoPath != null && File(d.photoPath!).existsSync();

    final vehicule = [d.marque, d.modele].where((s) => s.isNotEmpty).join(' ');
    final infos = <String>[
      if (vehicule.isNotEmpty) 'Véhicule : $vehicule',
      if (d.typeProbleme.isNotEmpty) 'Type de problème : ${d.typeProbleme}',
      if (d.cout != null) 'Coût : ${d.cout!.toStringAsFixed(2)} DT',
      if (d.dateReparation != null)
        'Date de réparation : ${_jour(d.dateReparation!)}',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(d.voyant),
        actions: [
          IconButton(
            tooltip: 'Choisir la date du rappel',
            icon: const Icon(Icons.edit_notifications_outlined),
            onPressed: () => _programmer(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (aPhoto)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: InteractiveViewer(
                child: Image.file(
                  File(d.photoPath!),
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Chip(
                label: Text(d.gravite.replaceAll('_', ' ')),
                backgroundColor: couleur.withValues(alpha: 0.2),
              ),
              const SizedBox(width: 8),
              Chip(label: Text(d.etat)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${_jour(d.date)} • ${d.kilometrage} km',
              style: const TextStyle(color: Neon.dim)),
          const SizedBox(height: 16),

          FilledButton.icon(
            onPressed: () => _programmer(context),
            icon: const Icon(Icons.edit_calendar),
            label: const Text('Choisir la date du rappel'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _tester(context),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Tester'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _annuler(context),
                  icon: const Icon(Icons.notifications_off_outlined),
                  label: const Text('Annuler'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pdf(context),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('PDF'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _modifier(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (infos.isNotEmpty)
            _bloc(context, 'Informations', infos.join('\n'), Neon.green),
          _bloc(context, 'Cause probable', d.causeProbable, couleur),
          _bloc(context, 'Conseil', d.conseil, Neon.cyan),
          if (d.description.isNotEmpty)
            _bloc(context, 'Note', d.description, Neon.dim),
        ],
      ),
    );
  }

  Widget _bloc(BuildContext context, String titre, String texte, Color glow) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        glow: glow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(texte),
          ],
        ),
      ),
    );
  }
}