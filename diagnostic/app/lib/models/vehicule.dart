class Vehicule {
  final int? id;
  final String marque;
  final String modele;
  final int annee;
  final String immatriculation;
  final int kilometrage;
  final String moteur;
  final String carburant;
  final bool actif;

  const Vehicule({
    this.id,
    required this.marque,
    required this.modele,
    required this.annee,
    required this.immatriculation,
    required this.kilometrage,
    this.moteur = '',
    this.carburant = 'Essence',
    this.actif = false,
  });

  String get nom => '$marque $modele';

  Map<String, dynamic> toMap() => {
        'marque': marque,
        'modele': modele,
        'annee': annee,
        'immatriculation': immatriculation,
        'kilometrage': kilometrage,
        'moteur': moteur,
        'carburant': carburant,
      };

  factory Vehicule.fromMap(Map<String, dynamic> m) => Vehicule(
        id: m['id'] as int?,
        marque: m['marque'] as String,
        modele: m['modele'] as String,
        annee: m['annee'] as int,
        immatriculation: m['immatriculation'] as String,
        kilometrage: m['kilometrage'] as int,
        moteur: (m['moteur'] as String?) ?? '',
        carburant: (m['carburant'] as String?) ?? 'Essence',
        actif: m['actif'] == 1,
      );
}
