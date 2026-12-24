const List<String> categoriesDepense = [
  'Carburant', 'Entretien', 'Assurance', 'Taxe',
  'Parking', 'Péage', 'Amende', 'Autre',
];

class Depense {
  const Depense({
    this.id,
    required this.vehicleId,
    required this.categorie,
    required this.montant,
    required this.date,
    this.note = '',
    this.litres,
    this.prixLitre,
  });

  final int? id;
  final int vehicleId;
  final String categorie;
  final double montant;
  final DateTime date;
  final String note;
  final double? litres; // carburant seulement
  final double? prixLitre; // carburant seulement

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'categorie': categorie,
      'montant': montant,
      'date': date.toIso8601String(),
      'note': note,
      'litres': litres,
      'prix_litre': prixLitre,
    };
  }

  factory Depense.fromMap(Map<String, Object?> map) {
    return Depense(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      categorie: map['categorie'] as String,
      montant: (map['montant'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      note: (map['note'] as String?) ?? '',
      litres: (map['litres'] as num?)?.toDouble(),
      prixLitre: (map['prix_litre'] as num?)?.toDouble(),
    );
  }
}

double totalDepenses(List<Depense> depenses) {
  return depenses.fold(0, (somme, d) => somme + d.montant);
}