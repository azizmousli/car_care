import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/services/driving_config.dart';
import 'package:projet_flutter/features/driving/services/trip_recorder.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';

/// Carte « Détection automatique » : l'interrupteur du mode auto.
class AutoModeCard extends StatelessWidget {
  const AutoModeCard({super.key, required this.recorder});

  final TripRecorder recorder;

  @override
  Widget build(BuildContext context) {
    final active = recorder.autoMode;
    final error = recorder.error;
    return SurfaceCard(
      borderColor: active ? AppColors.blue : Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: active
                    ? Icons.sensors_rounded
                    : Icons.sensors_off_rounded,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Détection automatique',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        active
                            ? 'Vos trajets démarrent et se terminent seuls'
                            : 'Désactivée',
                        key: ValueKey(active),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: active,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.blue,
                onChanged: recorder.setAutoMode,
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: active
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Départ au-dessus de '
                      '${DrivingConfig.startSpeedKmh.round()} km/h · '
                      'fin après ${DrivingConfig.stopIdle.inMinutes} min '
                      'd’arrêt.',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error,
                      style: const TextStyle(
                        color: AppColors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                  if (recorder.blockedBy != null)
                    TextButton(
                      onPressed: recorder.openSettings,
                      child: const Text('Réglages'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
