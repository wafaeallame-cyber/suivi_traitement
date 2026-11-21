class Medicament {
  final int? id;
  final String nom;
  final String forme;
  final String dosage;

  // Gestion du stock
  final double stockActuel;
  final double seuilAlerte;
  final String unite;

  // Informations supplémentaires
  final DateTime? datePeremption;
  final String? imagePath;
  final String notes;

  Medicament({
    this.id,
    required this.nom,
    this.forme = '',
    this.dosage = '',
    this.stockActuel = 0,
    this.seuilAlerte = 5,
    this.unite = 'comprimé',
    this.datePeremption,
    this.imagePath,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'forme': forme,
        'dosage': dosage,
        'stock_actuel': stockActuel,
        'seuil_alerte': seuilAlerte,
        'unite': unite,
        'date_peremption':
            datePeremption?.toIso8601String(),
        'image_path': imagePath,
        'notes': notes,
      };

  factory Medicament.fromMap(Map<String, dynamic> m) =>
      Medicament(
        id: m['id'] as int?,
        nom: m['nom'] as String,
        forme: (m['forme'] ?? '') as String,
        dosage: (m['dosage'] ?? '') as String,
        stockActuel:
            (m['stock_actuel'] as num?)?.toDouble() ?? 0,
        seuilAlerte:
            (m['seuil_alerte'] as num?)?.toDouble() ?? 5,
        unite: (m['unite'] ?? 'comprimé') as String,
        datePeremption: m['date_peremption'] == null
            ? null
            : DateTime.parse(m['date_peremption'] as String),
        imagePath: m['image_path'] as String?,
        notes: (m['notes'] ?? '') as String,
      );
}