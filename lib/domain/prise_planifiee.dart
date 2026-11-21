import 'traitement.dart';

class PrisePlanifiee {
  final int? id;
  final int traitementId;
  final DateTime dateHeure;
  final String statut;
  final DateTime? priseReelle;

  PrisePlanifiee({
    this.id,
    required this.traitementId,
    required this.dateHeure,
    this.statut = 'planifiee',
    this.priseReelle,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'traitement_id': traitementId,
        'date_heure': dateHeure.toIso8601String(),
        'statut': statut,
        'prise_reelle': priseReelle?.toIso8601String(),
      };

  factory PrisePlanifiee.fromMap(Map<String, dynamic> m) =>
      PrisePlanifiee(
        id: m['id'] as int?,
        traitementId: m['traitement_id'] as int,
        dateHeure: DateTime.parse(m['date_heure'] as String),
        statut: m['statut'] as String,
        priseReelle: m['prise_reelle'] == null
            ? null
            : DateTime.parse(m['prise_reelle'] as String),
      );
}

List<PrisePlanifiee> genererPrises(Traitement t, int traitementId) {
  final prises = <PrisePlanifiee>[];

  for (var jour = 0; jour < t.dureeJours; jour++) {
    for (final h in t.horaires) {
      final parts = h.split(':');

      prises.add(
        PrisePlanifiee(
          traitementId: traitementId,
          dateHeure: DateTime(
            t.dateDebut.year,
            t.dateDebut.month,
            t.dateDebut.day + jour,
            int.parse(parts[0]),
            int.parse(parts[1]),
          ),
        ),
      );
    }
  }

  return prises;
}