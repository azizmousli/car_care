import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../theme/app_colors.dart';
import '../services/vibration_service.dart';

class VibrationTestScreen extends StatefulWidget {
  const VibrationTestScreen({super.key});

  @override
  State<VibrationTestScreen> createState() => _VibrationTestScreenState();
}

class _VibrationTestScreenState extends State<VibrationTestScreen> {
  int _duration = 10;
  int _remaining = 0;
  bool _running = false;
  String? _error;
  StreamSubscription<AccelerometerEvent>? _sub;
  Timer? _timer;
  final List<double> _samples = [];

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _start() {
    _samples.clear();
    setState(() {
      _running = true;
      _remaining = _duration;
      _error = null;
    });
    try {
      _sub =
          accelerometerEventStream(
            samplingPeriod: SensorInterval.gameInterval,
          ).listen(
            (e) => _samples.add(magnitude(e.x, e.y, e.z)),
            onError: (_) => _fail('Capteur indisponible sur cet appareil.'),
            cancelOnError: true,
          );
    } catch (_) {
      _fail('Capteur indisponible sur cet appareil.');
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) _finish();
    });
  }

  void _stop() {
    _timer?.cancel();
    _sub?.cancel();
    _timer = null;
    _sub = null;
  }

  void _finish() {
    _stop();
    final result = computeVibration(_samples);
    if (result == null) {
      _fail('Aucune mesure reçue. Saisissez une note manuelle à la place.');
      return;
    }
    Navigator.of(context).pop(result);
  }

  void _fail(String message) {
    _stop();
    if (!mounted) return;
    setState(() {
      _running = false;
      _error = message;
    });
  }

  void _cancel() {
    _stop();
    setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _running ? (_duration - _remaining) / _duration : 0.0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Test de vibration'),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Posez le téléphone à plat, bien stable, dans la voiture. '
              'Ne le touchez pas pendant la mesure.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              children: [
                for (final s in [10, 20, 30])
                  ChoiceChip(
                    label: Text('$s s'),
                    selected: _duration == s,
                    onSelected: _running
                        ? null
                        : (_) => setState(() => _duration = s),
                  ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: AppColors.blueSoft,
                      color: AppColors.blue,
                    ),
                  ),
                  Text(
                    _running ? '$_remaining s' : '$_duration s',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.red),
                ),
              ),
            FilledButton(
              onPressed: _running ? _cancel : _start,
              style: FilledButton.styleFrom(
                backgroundColor: _running ? AppColors.red : AppColors.blue,
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(_running ? 'Annuler' : 'Démarrer le test'),
            ),
          ],
        ),
      ),
    );
  }
}
