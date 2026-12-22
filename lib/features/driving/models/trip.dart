/// Un trajet enregistré (table `trip`).
///
/// Unités : [distance] en km, [duration] en secondes, [maxSpeed] en km/h,
/// [drivingScore] de 0 à 100 (indicatif).
class Trip {
  const Trip({
    this.id,
    required this.vehicleId,
    required this.startDate,
    required this.distance,
    required this.duration,
    this.maxSpeed,
    this.drivingScore,
  });

  final int? id;
  final int vehicleId;
  final DateTime startDate;
  final double distance;
  final int duration;
  final double? maxSpeed;
  final int? drivingScore;

  /// Vitesse moyenne en km/h (0 si la durée est nulle).
  double get averageSpeed => duration == 0 ? 0 : distance / (duration / 3600);

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'vehicle_id': vehicleId,
    'start_date': startDate.toIso8601String(),
    'distance': distance,
    'duration': duration,
    'max_speed': maxSpeed,
    'driving_score': drivingScore,
  };

  factory Trip.fromMap(Map<String, Object?> map) => Trip(
    id: map['id'] as int?,
    vehicleId: map['vehicle_id']! as int,
    startDate: DateTime.parse(map['start_date']! as String),
    distance: (map['distance']! as num).toDouble(),
    duration: (map['duration']! as num).toInt(),
    maxSpeed: (map['max_speed'] as num?)?.toDouble(),
    drivingScore: (map['driving_score'] as num?)?.toInt(),
  );
}
