const List<String> maintenanceTypes = [
  'Vidange',
  'Pneus',
  'Freins',
  'Batterie',
  'Filtres',
  'Distribution',
  'Contrôle',
  'Autre',
];

class Intervention {
  const Intervention({
    this.id,
    required this.vehicleId,
    required this.type,
    required this.date,
    required this.mileage,
    this.garage = '',
    this.cost = 0,
    this.notes = '',
    this.vibrationAvg,
    this.vibrationPeak,
  });

  final int? id;
  final int vehicleId;
  final String type;
  final DateTime date;
  final int mileage;
  final String garage;
  final double cost;
  final String notes;
  final double? vibrationAvg;
  final double? vibrationPeak;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'type': type,
      'date': date.toIso8601String(),
      'mileage': mileage,
      'garage': garage,
      'cost': cost,
      'notes': notes,
      'vibration_avg': vibrationAvg,
      'vibration_peak': vibrationPeak,
    };
  }

  factory Intervention.fromMap(Map<String, Object?> map) {
    return Intervention(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      type: map['type'] as String,
      date: DateTime.parse(map['date'] as String),
      mileage: map['mileage'] as int,
      garage: (map['garage'] as String?) ?? '',
      cost: (map['cost'] as num?)?.toDouble() ?? 0,
      notes: (map['notes'] as String?) ?? '',
      vibrationAvg: (map['vibration_avg'] as num?)?.toDouble(),
      vibrationPeak: (map['vibration_peak'] as num?)?.toDouble(),
    );
  }
}
