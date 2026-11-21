import '../domain/prise_planifiee.dart';
import '../domain/traitement.dart';
import '../services/stock_notification_service.dart';
import 'database_helper.dart';

class TraitementRepository {
  Future<List<Traitement>> getAll() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.rawQuery('''
      SELECT t.*, m.nom AS medicament_nom
      FROM traitement t
      JOIN medicament m ON m.id = t.medicament_id
      ORDER BY t.actif DESC, t.date_debut DESC
    ''');

    return rows.map(Traitement.fromMap).toList();
  }

  Future<int> add(Traitement t) async {
    final db = await DatabaseHelper.instance.database;

    final id = await db.transaction((txn) async {
      final id = await txn.insert(
        'traitement',
        t.toMap()..remove('id'),
      );

      for (final p in genererPrises(t, id)) {
        await txn.insert(
          'prise_planifiee',
          p.toMap()..remove('id'),
        );
      }

      return id;
    });

    await StockNotificationService.refreshAll();

    return id;
  }

  Future<void> update(Traitement t) async {
    if (t.id == null) {
      throw Exception('Identifiant du traitement manquant.');
    }

    final db = await DatabaseHelper.instance.database;
    final maintenant = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      final anciensTraitements = await txn.query(
        'traitement',
        where: 'id = ?',
        whereArgs: [t.id],
        limit: 1,
      );

      if (anciensTraitements.isEmpty) {
        throw Exception('Traitement introuvable.');
      }

      final ancien = anciensTraitements.first;

      final ancienMedicamentId =
          (ancien['medicament_id'] as num).toInt();

      final ancienneQuantite =
          (ancien['quantite_par_prise'] as num).toDouble();

      final medicamentModifie =
          ancienMedicamentId != t.medicamentId;

      final quantiteModifiee =
          ancienneQuantite != t.quantiteParPrise;

      if (medicamentModifie || quantiteModifiee) {
        final prisesEffectuees = await txn.query(
          'prise_planifiee',
          columns: ['id'],
          where: "traitement_id = ? AND statut = 'prise'",
          whereArgs: [t.id],
          limit: 1,
        );

        if (prisesEffectuees.isNotEmpty) {
          throw Exception(
            'Impossible de modifier le médicament ou la quantité '
            'car ce traitement contient déjà des prises effectuées.',
          );
        }
      }

      final donnees = t.toMap()..remove('id');

      await txn.update(
        'traitement',
        donnees,
        where: 'id = ?',
        whereArgs: [t.id],
      );

      await txn.delete(
        'prise_planifiee',
        where: '''
          traitement_id = ?
          AND statut = 'planifiee'
          AND date_heure >= ?
        ''',
        whereArgs: [t.id, maintenant],
      );

      final nouvellesPrises = genererPrises(t, t.id!);

      for (final p in nouvellesPrises) {
        if (!p.dateHeure.isBefore(DateTime.now())) {
          await txn.insert(
            'prise_planifiee',
            p.toMap()..remove('id'),
          );
        }
      }
    });

    await StockNotificationService.refreshAll();
  }

  Future<int> renouveler(
    Traitement ancien,
    DateTime nouvelleDateDebut,
    int nouvelleDuree,
  ) async {
    final nouveau = Traitement(
      medicamentId: ancien.medicamentId,
      medicamentNom: ancien.medicamentNom,
      dose: ancien.dose,
      quantiteParPrise: ancien.quantiteParPrise,
      horaires: ancien.horaires,
      dateDebut: nouvelleDateDebut,
      dureeJours: nouvelleDuree,
      repas: ancien.repas,
      actif: true,
    );

    return add(nouveau);
  }

  Future<List<PrisePlanifiee>> getPrises(int traitementId) async {
    final db = await DatabaseHelper.instance.database;

    await db.rawUpdate('''
      UPDATE prise_planifiee
      SET statut = 'oubliee'
      WHERE traitement_id = ?
      AND statut = 'planifiee'
      AND date_heure < ?
    ''', [
      traitementId,
      DateTime.now().toIso8601String(),
    ]);

    final rows = await db.query(
      'prise_planifiee',
      where: 'traitement_id = ?',
      whereArgs: [traitementId],
      orderBy: 'date_heure ASC',
    );

    return rows.map(PrisePlanifiee.fromMap).toList();
  }

  Future<void> changerStatut(
    int priseId,
    String statut,
  ) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final prises = await txn.query(
        'prise_planifiee',
        where: 'id = ?',
        whereArgs: [priseId],
        limit: 1,
      );

      if (prises.isEmpty) {
        throw Exception('Prise introuvable.');
      }

      final prise = prises.first;
      final ancienStatut = prise['statut'] as String;

      var stockDeducted =
          (prise['stock_deducted'] as num?)?.toInt() ?? 0;

      final traitementId =
          (prise['traitement_id'] as num).toInt();

      final traitements = await txn.query(
        'traitement',
        columns: [
          'medicament_id',
          'quantite_par_prise',
        ],
        where: 'id = ?',
        whereArgs: [traitementId],
        limit: 1,
      );

      if (traitements.isEmpty) {
        throw Exception('Traitement introuvable.');
      }

      final traitement = traitements.first;
      final medicamentId =
          (traitement['medicament_id'] as num).toInt();

      final quantite =
          (traitement['quantite_par_prise'] as num).toDouble();

      if (ancienStatut != 'prise' &&
          statut == 'prise' &&
          stockDeducted == 0) {
        if (!quantite.isFinite || quantite <= 0) {
          throw Exception('Quantité de prise invalide.');
        }

        final medicaments = await txn.query(
          'medicament',
          columns: ['stock_actuel'],
          where: 'id = ?',
          whereArgs: [medicamentId],
          limit: 1,
        );

        if (medicaments.isEmpty) {
          throw Exception('Médicament introuvable.');
        }

        final stock =
            (medicaments.first['stock_actuel'] as num).toDouble();

        if (stock < quantite) {
          throw Exception(
            'Stock insuffisant. Disponible : $stock',
          );
        }

        await txn.update(
          'medicament',
          {'stock_actuel': stock - quantite},
          where: 'id = ?',
          whereArgs: [medicamentId],
        );

        await txn.insert('stock_mouvement', {
          'medicament_id': medicamentId,
          'type': 'retrait',
          'quantite': quantite,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Prise de médicament effectuée',
          'traitement_id': traitementId,
          'prise_id': priseId,
        });

        stockDeducted = 1;
      }

      if (ancienStatut == 'prise' &&
          statut != 'prise' &&
          stockDeducted == 1) {
        await txn.rawUpdate(
          '''
          UPDATE medicament
          SET stock_actuel = stock_actuel + ?
          WHERE id = ?
          ''',
          [quantite, medicamentId],
        );

        await txn.insert('stock_mouvement', {
          'medicament_id': medicamentId,
          'type': 'ajout',
          'quantite': quantite,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Annulation de prise : stock restitué',
          'traitement_id': traitementId,
          'prise_id': priseId,
        });

        stockDeducted = 0;
      }

      await txn.update(
        'prise_planifiee',
        {
          'statut': statut,
          'prise_reelle': statut == 'prise'
              ? DateTime.now().toIso8601String()
              : null,
          'stock_deducted': stockDeducted,
        },
        where: 'id = ?',
        whereArgs: [priseId],
      );
    });

    await StockNotificationService.refreshAll();
  }

  Future<void> arreter(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      await txn.update(
        'traitement',
        {'actif': 0},
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.delete(
        'prise_planifiee',
        where: "traitement_id = ? AND statut = 'planifiee' AND date_heure > ?",
        whereArgs: [
          id,
          DateTime.now().toIso8601String(),
        ],
      );
    });

    await StockNotificationService.refreshAll();
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'traitement',
      where: 'id = ?',
      whereArgs: [id],
    );

    await StockNotificationService.refreshAll();
  }
}