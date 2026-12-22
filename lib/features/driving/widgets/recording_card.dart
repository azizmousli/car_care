import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/services/trip_recorder.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';
import 'package:projet_flutter/features/driving/widgets/trip_formatters.dart';

/// Carte du trajet en cours : chronomètre, distance, vitesses, bouton Terminer.
class RecordingCard extends StatelessWidget {
  const RecordingCard({super.key, required this.recorder});

  final TripRecorder recorder;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A4484), Color(0xFF0B1E45), AppColors.navyDeep],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2914325F),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                PulseDot(),
                SizedBox(width: 10),
                Text(
                  'TRAJET EN COURS',
                  style: TextStyle(
                    color: Color(0xFF9EC4FF),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              formatClock(recorder.elapsed),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _Stat(
                  label: 'Distance',
                  value: formatDistance(recorder.distanceKm),
                ),
                _Stat(
                  label: 'Vitesse',
                  value: '${recorder.currentSpeedKmh.round()} km/h',
                ),
                _Stat(
                  label: 'Maximum',
                  value: '${recorder.maxSpeedKmh.round()} km/h',
                ),
                _Stat(label: 'Score', value: '${recorder.liveScore ?? 100}'),
              ],
            ),
            const SizedBox(height: 18),
            PrimaryActionButton(
              label: 'Terminer le trajet',
              icon: Icons.stop_rounded,
              color: AppColors.red,
              onPressed: recorder.stopManual,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
