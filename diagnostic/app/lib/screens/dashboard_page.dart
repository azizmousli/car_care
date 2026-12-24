import 'dart:math';
import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/diagnostic.dart';
import '../models/vehicule.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'diagnostic_detail_page.dart';
import 'entretien_page.dart';
import 'stats_page.dart';
import 'vehicules_page.dart';

Color _couleur(String g) {
  switch (g) {
    case 'urgent':
      return Neon.pink;
    case 'a_surveiller':
      return Neon.orange;
    default:
      return Neon.green;
  }
}

String _libelle(String g) {
  switch (g) {
    case 'urgent':
      return 'Critique';
    case 'a_surveiller':
      return 'À surveiller';
    default:
      return 'Information';
  }
}

int _priorite(String g) => g == 'urgent' ? 0 : (g == 'a_surveiller' ? 1 : 2);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<Diagnostic>> _future;
  Vehicule? _vehicule;

  @override
  void initState() {
    super.initState();
    _future = DbHelper.instance.getAll();
    _chargerVehicule();
  }

  Future<void> _chargerVehicule() async {
    final v = await DbHelper.instance.vehiculeActif();
    if (mounted) setState(() => _vehicule = v);
  }

  Future<void> _ouvrirVehicules() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VehiculesPage()),
    );
    if (!mounted) return;
    setState(() {
      _future = DbHelper.instance.getAll();
    });
    await _chargerVehicule();
  }

  Future<void> _testerNotification() async {
    try {
      await ReminderService.instance.showSimple(
        'Car Care',
        'Les notifications fonctionnent ✅',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur notification : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            colors: [Neon.cyan, Color(0xFF7C9CFF)],
          ).createShader(r),
          child: const Text(
            'GESTION DIAGNOSTIC',
            style: TextStyle(color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Entretien',
            icon: const Icon(Icons.build_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EntretienPage())),
          ),
          IconButton(
            tooltip: 'Statistiques',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const StatsPage())),
          ),
          IconButton(
            tooltip: 'Tester les notifications',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: _testerNotification,
          ),
        ],
      ),
      body: FutureBuilder<List<Diagnostic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erreur : ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          final actifs = all.where((d) => d.etat == 'actif').toList();
          final nbInfo = actifs.where((d) => d.gravite == 'information').length;
          final nbSurv =
              actifs.where((d) => d.gravite == 'a_surveiller').length;
          final nbUrg = actifs.where((d) => d.gravite == 'urgent').length;

          actifs.sort((a, b) {
            final c = _priorite(a.gravite).compareTo(_priorite(b.gravite));
            return c != 0 ? c : b.date.compareTo(a.date);
          });

          // Diagnostics créés par jour sur les 7 derniers jours
          final now = DateTime.now();
          final jours = List.generate(7, (i) {
            final j = now.subtract(Duration(days: 6 - i));
            final cle = j.toIso8601String().substring(0, 10);
            return all
                .where((d) =>
                    d.date.length >= 10 && d.date.substring(0, 10) == cle)
                .length;
          });

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // ---- Véhicule actif ----
              GlassCard(
                onTap: _ouvrirVehicules,
                child: Row(
                  children: [
                    const Icon(Icons.directions_car, color: Neon.cyan),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _vehicule == null
                            ? 'Ajouter mon véhicule'
                            : '${_vehicule!.nom} • ${_vehicule!.immatriculation} • ${_vehicule!.kilometrage} km',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- État global ----
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('État global',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        SizedBox(
                          width: 130,
                          height: 130,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(130, 130),
                                painter: _DonutPainter(
                                  [
                                    nbInfo.toDouble(),
                                    nbSurv.toDouble(),
                                    nbUrg.toDouble()
                                  ],
                                  const [Neon.green, Neon.orange, Neon.pink],
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${actifs.length}',
                                      style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800)),
                                  const Text('actifs',
                                      style: TextStyle(
                                          color: Neon.dim, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _legende(Neon.green, 'Information', nbInfo),
                              _legende(Neon.orange, 'À surveiller', nbSurv),
                              _legende(Neon.pink, 'Critique', nbUrg),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- Flux d'alertes ----
              GlassCard(
                glow: Neon.pink,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Flux d'alertes",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (actifs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Aucune alerte active',
                            style: TextStyle(color: Neon.dim)),
                      ),
                    for (final d in actifs.take(3)) _alerte(context, d),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- Historique 7 jours ----
              GlassCard(
                glow: Neon.pink,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Historique des diagnostics',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const Text('7 derniers jours',
                        style: TextStyle(color: Neon.dim, fontSize: 12)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: CustomPaint(painter: _LinePainter(jours)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _legende(Color c, String texte, int n) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: c, blurRadius: 8)],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(texte)),
            Text('$n', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _alerte(BuildContext context, Diagnostic d) {
    final c = _couleur(d.gravite);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => DiagnosticDetailPage(diagnostic: d)),
          );
          if (!mounted) return;
          setState(() {
            _future = DbHelper.instance.getAll();
          });
          await _chargerVehicule();
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.voyant,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${_libelle(d.gravite)} • ${d.kilometrage} km',
                        style: TextStyle(color: c, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: c, blurRadius: 8)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Anneau lumineux ----------
class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  _DonutPainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 12,
    );
    canvas.drawArc(
      rect,
      0,
      2 * pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = Colors.white10,
    );

    final total = values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return;

    final nonZero = values.where((v) => v > 0).length;
    final gap = nonZero > 1 ? 0.16 : 0.0;
    double start = -pi / 2;

    for (var i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final sweep = values[i] / total * 2 * pi;

      canvas.drawArc(
        rect,
        start + gap / 2,
        sweep - gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.round
          ..color = colors[i].withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawArc(
        rect,
        start + gap / 2,
        sweep - gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}

// ---------- Courbe lumineuse ----------
class _LinePainter extends CustomPainter {
  final List<int> data;
  _LinePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = max(1, data.reduce(max)).toDouble();
    final dx = size.width / (data.length - 1);
    final pts = [
      for (var i = 0; i < data.length; i++)
        Offset(i * dx, size.height - 8 - (data[i] / maxV) * (size.height - 20)),
    ];

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final mid = (pts[i - 1].dx + pts[i].dx) / 2;
      line.cubicTo(mid, pts[i - 1].dy, mid, pts[i].dy, pts[i].dx, pts[i].dy);
    }

    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Neon.cyan.withValues(alpha: 0.35), Colors.transparent],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Neon.cyan.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = Neon.cyan,
    );
    for (final p in pts) {
      canvas.drawCircle(p, 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}