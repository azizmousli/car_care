import 'package:flutter/material.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/models/trip.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';
import 'package:projet_flutter/features/driving/widgets/trip_formatters.dart';

/// Une ligne de la liste des trajets.
class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color _scoreColor(int score) {
    if (score >= 80) {
      return AppColors.green;
    }
    if (score >= 50) {
      return AppColors.orange;
    }
    return AppColors.red;
  }

  @override
  Widget build(BuildContext context) {
    final score = trip.drivingScore;
    final details = <String>[
      formatDistance(trip.distance),
      formatDuration(trip.duration),
      if (trip.maxSpeed != null) 'max ${trip.maxSpeed!.round()} km/h',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  if (score == null)
                    const IconTile(icon: Icons.route_rounded)
                  else
                    IconTile(
                      icon: Icons.speed_rounded,
                      color: _scoreColor(score),
                      background: _scoreColor(score).withValues(alpha: 0.14),
                    ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatTripDate(trip.startDate),
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          details.join(' · '),
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (score != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Text(
                        '$score',
                        style: TextStyle(
                          color: _scoreColor(score),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Supprimer',
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: AppColors.red,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
