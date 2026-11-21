class Traitement {
  final int? id;
  final int medicamentId;
  final String? medicamentNom;
  final String dose;
  final double quantiteParPrise;
  final List<String> horaires;
  final DateTime dateDebut;
  final int dureeJours;
  final String repas;
  final bool actif;

  Traitement({
    this.id,
    required this.medicamentId,
    this.medicamentNom,
    required this.dose,
    this.quantiteParPrise = 1,
    required this.horaires,
    required this.dateDebut,
    required this.dureeJours,
    this.repas = 'indifferent',
    this.actif = true,
  });

  DateTime get dateFin => DateTime(
        dateDebut.year,
        dateDebut.month,
        dateDebut.day + dureeJours - 1,
      );

  String get repasLabel {
    switch (repas) {
      case 'avant':
        return 'Avant repas';
      case 'apres':
        return 'Après repas';
      default:
        return 'Peu importe';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'medicament_id': medicamentId,
        'dose': dose,
        'quantite_par_prise': quantiteParPrise,
        'horaires': horaires.join(','),
        'date_debut': dateDebut.toIso8601String().substring(0, 10),
        'duree_jours': dureeJours,
        'repas': repas,
        'actif': actif ? 1 : 0,
      };

  factory Traitement.fromMap(Map<String, dynamic> m) => Traitement(
        id: m['id'] as int?,
        medicamentId: m['medicament_id'] as int,
        medicamentNom: m['medicament_nom'] as String?,
        dose: m['dose'] as String,
        quantiteParPrise:
            (m['quantite_par_prise'] as num?)?.toDouble() ?? 1,
        horaires: (m['horaires'] as String).split(','),
        dateDebut: DateTime.parse(m['date_debut'] as String),
        dureeJours: m['duree_jours'] as int,
        repas: (m['repas'] ?? 'indifferent') as String,
        actif: m['actif'] == 1,
      );
}