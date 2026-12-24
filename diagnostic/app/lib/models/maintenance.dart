import 'package:flutter/material.dart';

/// Type d'entretien avec ses intervalles par défaut.
/// 0 = pas de règle (kilométrage ou date).
class TypeEntretien {
  final String id;
  final String nom;
  final IconData icone;
  final int intervalleKm;
  final int intervalleMois;
  const TypeEntretien(
      this.id, this.nom, this.icone, this.intervalleKm, this.intervalleMois);
}

const typesEntretien = <TypeEntretien>[
  TypeEntretien('vidange', 'Vidange huile moteur', Icons.oil_barrel, 10000, 12),
  TypeEntretien('filtres', 'Filtres (air, huile, habitacle)', Icons.air, 15000, 12),
  TypeEntretien('pneus', 'Pneus', Icons.tire_repair, 40000, 48),
  TypeEntretien('freins', 'Freins (plaquettes, disques)', Icons.car_repair, 30000, 24),
  TypeEntretien('batterie', 'Batterie', Icons.battery_charging_full, 0, 48),
  TypeEntretien('autre', 'Autre réparation', Icons.build, 0, 0),
];

TypeEntretien typeParId(String id) => typesEntretien.firstWhere(
      (t) => t.id == id,
      orElse: () => typesEntretien.last,
    );

class Maintenance {
  int? id;
  int vehiculeId;
  String type;
  String date; // yyyy-MM-dd
  int kilometrage;
  double? cout;
  String garage;
  String remarque;
  String? photoFacture;
  int? diagnosticId; // lien futur avec un diagnostic
  int intervalleKm;
  int intervalleMois;

  Maintenance({
    this.id,
    required this.vehiculeId,
    required this.type,
    required this.date,
    required this.kilometrage,
    this.cout,
    this.garage = '',
    this.remarque = '',
    this.photoFacture,
    this.diagnosticId,
    this.intervalleKm = 0,
    this.intervalleMois = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehiculeId': vehiculeId,
        'type': type,
        'date': date,
        'kilometrage': kilometrage,
        'cout': cout,
        'garage': garage,
        'remarque': remarque,
        'photoFacture': photoFacture,
        'diagnosticId': diagnosticId,
        'intervalleKm': intervalleKm,
        'intervalleMois': intervalleMois,
      };

  factory Maintenance.fromMap(Map<String, dynamic> m) => Maintenance(
        id: m['id'] as int?,
        vehiculeId: m['vehiculeId'] as int,
        type: m['type'] as String,
        date: m['date'] as String,
        kilometrage: m['kilometrage'] as int,
        cout: (m['cout'] as num?)?.toDouble(),
        garage: (m['garage'] as String?) ?? '',
        remarque: (m['remarque'] as String?) ?? '',
        photoFacture: m['photoFacture'] as String?,
        diagnosticId: m['diagnosticId'] as int?,
        intervalleKm: (m['intervalleKm'] as int?) ?? 0,
        intervalleMois: (m['intervalleMois'] as int?) ?? 0,
      );
}
