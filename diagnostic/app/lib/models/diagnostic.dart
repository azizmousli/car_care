class Diagnostic {
  int? id;
  String voyant;
  String? photoPath;
  String description;
  String gravite;
  String causeProbable;
  String conseil;
  String date;
  int kilometrage;
  String etat;
  String marque;
  String modele;
  String typeProbleme;
  double? cout;
  String? dateReparation;

  Diagnostic({
    this.id,
    required this.voyant,
    this.photoPath,
    this.description = '',
    required this.gravite,
    required this.causeProbable,
    required this.conseil,
    required this.date,
    required this.kilometrage,
    this.etat = 'actif',
    this.marque = '',
    this.modele = '',
    this.typeProbleme = '',
    this.cout,
    this.dateReparation,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'voyant': voyant,
        'photoPath': photoPath,
        'description': description,
        'gravite': gravite,
        'causeProbable': causeProbable,
        'conseil': conseil,
        'date': date,
        'kilometrage': kilometrage,
        'etat': etat,
        'marque': marque,
        'modele': modele,
        'typeProbleme': typeProbleme,
        'cout': cout,
        'dateReparation': dateReparation,
      };

  factory Diagnostic.fromMap(Map<String, dynamic> m) => Diagnostic(
        id: m['id'],
        voyant: m['voyant'],
        photoPath: m['photoPath'],
        description: m['description'] ?? '',
        gravite: m['gravite'],
        causeProbable: m['causeProbable'] ?? '',
        conseil: m['conseil'] ?? '',
        date: m['date'],
        kilometrage: m['kilometrage'],
        etat: m['etat'],
        marque: m['marque'] ?? '',
        modele: m['modele'] ?? '',
        typeProbleme: m['typeProbleme'] ?? '',
        cout: (m['cout'] as num?)?.toDouble(),
        dateReparation: m['dateReparation'],
      );
}