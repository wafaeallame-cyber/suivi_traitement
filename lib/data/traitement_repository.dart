
import '../domain/prise_planifiee.dart';
import '../domain/traitement.dart';
import '../services/stock_notification_service.dart';
import '../services/sync_service.dart';
import 'database_helper.dart';

class TraitementRepository {
  String get _userId => DatabaseHelper.instance.currentUserId;

  Map<String, dynamic> _syncData() => {
        'user_id': _userId,
        'sync_status': 'pending',
        'updated_at': DateTime.now().toIso8601String(),
      };

  Future<List<Traitement>> getAll() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.rawQuery('''
      SELECT t.*, m.nom AS medicament_nom
      FROM traitement t
      JOIN medicament m ON m.id = t.medicament_id
      WHERE t.user_id = ?
        AND t.is_deleted = 0
        AND m.user_id = ?
        AND m.is_deleted = 0
      ORDER BY t.actif DESC, t.date_debut DESC
    ''', [_userId, _userId]);

    return rows.map(Traitement.fromMap).toList();
  }

  // Ajouter un nouveau traitement.
  Future<int> add(Traitement t) async {
    final db = await DatabaseHelper.instance.database;

    final id = await db.transaction((txn) async {
      final medicaments = await txn.query(
        'medicament',
        columns: ['id'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [t.medicamentId, _userId],
        limit: 1,
      );

      if (medicaments.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final data = t.toMap()
        ..remove('id')
        ..addAll(_syncData());

      final id = await txn.insert('traitement', data);

      for (final p in genererPrises(t, id)) {
        final priseData = p.toMap()
          ..remove('id')
          ..addAll(_syncData());

        await txn.insert('prise_planifiee', priseData);
      }

      return id;
    });

    await StockNotificationService.refreshAll();

    try {
      final sync = SyncService();
      await sync.synchroniserMedicaments();
      await sync.synchroniserTraitements();
      await sync.synchroniserPrisesPlanifiees();

      print('Traitement $id et ses prises synchronisés avec Supabase.');
    } catch (e) {
      print('Erreur synchronisation traitement $id : $e');
    }

    return id;
  }

  Future<void> update(Traitement t) async {
    if (t.id == null) {
      throw Exception('Identifiant du traitement manquant.');
    }

    final db = await DatabaseHelper.instance.database;
    final maintenant = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      final anciens = await txn.query(
        'traitement',
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [t.id, _userId],
        limit: 1,
      );

      if (anciens.isEmpty) {
        throw Exception('Traitement introuvable.');
      }

      final ancien = anciens.first;

      final ancienMedicamentId =
          (ancien['medicament_id'] as num).toInt();

      final ancienneQuantite =
          (ancien['quantite_par_prise'] as num).toDouble();

      if (ancienMedicamentId != t.medicamentId ||
          ancienneQuantite != t.quantiteParPrise) {
        final prisesEffectuees = await txn.query(
          'prise_planifiee',
          columns: ['id'],
          where: '''
            traitement_id = ?
            AND user_id = ?
            AND statut = 'prise'
            AND is_deleted = 0
          ''',
          whereArgs: [t.id, _userId],
          limit: 1,
        );

        if (prisesEffectuees.isNotEmpty) {
          throw Exception(
            'Impossible de modifier le médicament ou la quantité '
            'car ce traitement contient déjà des prises effectuées.',
          );
        }
      }

      final medicaments = await txn.query(
        'medicament',
        columns: ['id'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [t.medicamentId, _userId],
        limit: 1,
      );

      if (medicaments.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final donnees = t.toMap()
        ..remove('id')
        ..addAll(_syncData());

      await txn.update(
        'traitement',
        donnees,
        where: 'id = ? AND user_id = ?',
        whereArgs: [t.id, _userId],
      );

      await txn.update(
        'prise_planifiee',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: '''
          traitement_id = ?
          AND user_id = ?
          AND statut = 'planifiee'
          AND date_heure >= ?
          AND is_deleted = 0
        ''',
        whereArgs: [t.id, _userId, maintenant],
      );

      final nouvellesPrises = genererPrises(t, t.id!);

      for (final p in nouvellesPrises) {
        if (!p.dateHeure.isBefore(DateTime.now())) {
          final priseData = p.toMap()
            ..remove('id')
            ..addAll(_syncData());

          await txn.insert('prise_planifiee', priseData);
        }
      }
    });

    await StockNotificationService.refreshAll();

    try {
      final sync = SyncService();
      await sync.synchroniserTraitements();
      await sync.synchroniserSuppressionsPrisesPlanifiees();
      await sync.synchroniserPrisesPlanifiees();
    } catch (e) {
      print('Erreur synchronisation modification traitement : $e');
      rethrow;
    }
  }

  // Renouveler un traitement actif : créer un nouveau cycle.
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

  // Reprendre le même traitement arrêté sans créer un nouvel enregistrement.
  Future<void> reprendre(
    Traitement traitement,
    DateTime nouvelleDateDebut,
    int nouvelleDuree,
  ) async {
    if (traitement.id == null) {
      throw Exception('Identifiant du traitement manquant.');
    }

    if (nouvelleDuree < 1 || nouvelleDuree > 365) {
      throw Exception('La durée doit être comprise entre 1 et 365 jours.');
    }

    final db = await DatabaseHelper.instance.database;
    final maintenant = DateTime.now();

    final traitementRepris = Traitement(
      id: traitement.id,
      medicamentId: traitement.medicamentId,
      medicamentNom: traitement.medicamentNom,
      dose: traitement.dose,
      quantiteParPrise: traitement.quantiteParPrise,
      horaires: traitement.horaires,
      dateDebut: DateTime(
        nouvelleDateDebut.year,
        nouvelleDateDebut.month,
        nouvelleDateDebut.day,
      ),
      dureeJours: nouvelleDuree,
      repas: traitement.repas,
      actif: true,
    );

    await db.transaction((txn) async {
      final existant = await txn.query(
        'traitement',
        where: '''
          id = ?
          AND user_id = ?
          AND is_deleted = 0
        ''',
        whereArgs: [traitement.id, _userId],
        limit: 1,
      );

      if (existant.isEmpty) {
        throw Exception('Traitement introuvable.');
      }

      final medicaments = await txn.query(
        'medicament',
        columns: ['id'],
        where: '''
          id = ?
          AND user_id = ?
          AND is_deleted = 0
        ''',
        whereArgs: [traitement.medicamentId, _userId],
        limit: 1,
      );

      if (medicaments.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final donnees = traitementRepris.toMap()
        ..remove('id')
        ..addAll(_syncData());

      await txn.update(
        'traitement',
        donnees,
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [traitement.id, _userId],
      );

      // Supprimer les anciennes prises planifiées futures uniquement.
      // Les prises effectuées et l'historique restent conservés.
      await txn.update(
        'prise_planifiee',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: '''
          traitement_id = ?
          AND user_id = ?
          AND statut = 'planifiee'
          AND date_heure >= ?
          AND is_deleted = 0
        ''',
        whereArgs: [
          traitement.id,
          _userId,
          maintenant.toIso8601String(),
        ],
      );

      // Créer les nouvelles prises avec le même traitement_id.
      final nouvellesPrises = genererPrises(
        traitementRepris,
        traitement.id!,
      );

      for (final p in nouvellesPrises) {
        if (!p.dateHeure.isBefore(maintenant)) {
          final priseData = p.toMap()
            ..remove('id')
            ..addAll(_syncData());

          await txn.insert('prise_planifiee', priseData);
        }
      }
    });

    await StockNotificationService.refreshAll();

    try {
      final sync = SyncService();

      await sync.synchroniserTraitements();
      await sync.synchroniserSuppressionsPrisesPlanifiees();
      await sync.synchroniserPrisesPlanifiees();

      print('Traitement ${traitement.id} repris et synchronisé.');
    } catch (e) {
      print('Erreur synchronisation reprise traitement : $e');
      rethrow;
    }
  }

  Future<List<PrisePlanifiee>> getPrises(int traitementId) async {
    final db = await DatabaseHelper.instance.database;

    final traitements = await db.query(
      'traitement',
      columns: ['id'],
      where: 'id = ? AND user_id = ? AND is_deleted = 0',
      whereArgs: [traitementId, _userId],
      limit: 1,
    );

    if (traitements.isEmpty) {
      throw Exception('Traitement introuvable.');
    }

    await db.rawUpdate('''
      UPDATE prise_planifiee
      SET statut = 'oubliee',
          sync_status = 'pending',
          updated_at = ?
      WHERE traitement_id = ?
        AND user_id = ?
        AND statut = 'planifiee'
        AND date_heure < ?
        AND is_deleted = 0
    ''', [
      DateTime.now().toIso8601String(),
      traitementId,
      _userId,
      DateTime.now().toIso8601String(),
    ]);

    final rows = await db.query(
      'prise_planifiee',
      where: '''
        traitement_id = ?
        AND user_id = ?
        AND is_deleted = 0
      ''',
      whereArgs: [traitementId, _userId],
      orderBy: 'date_heure ASC',
    );

    return rows.map(PrisePlanifiee.fromMap).toList();
  }

  Future<void> changerStatut(
    int priseId,
    String statut,
  ) async {
    const statutsValides = [
      'planifiee',
      'prise',
      'oubliee',
      'reportee',
    ];

    if (!statutsValides.contains(statut)) {
      throw ArgumentError('Statut invalide.');
    }

    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final prises = await txn.query(
        'prise_planifiee',
        where: '''
          id = ?
          AND user_id = ?
          AND is_deleted = 0
        ''',
        whereArgs: [priseId, _userId],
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
        columns: ['medicament_id', 'quantite_par_prise'],
        where: '''
          id = ?
          AND user_id = ?
          AND is_deleted = 0
        ''',
        whereArgs: [traitementId, _userId],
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

      final medicaments = await txn.query(
        'medicament',
        columns: ['stock_actuel'],
        where: '''
          id = ?
          AND user_id = ?
          AND is_deleted = 0
        ''',
        whereArgs: [medicamentId, _userId],
        limit: 1,
      );

      if (medicaments.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      if (ancienStatut != 'prise' &&
          statut == 'prise' &&
          stockDeducted == 0) {
        if (!quantite.isFinite || quantite <= 0) {
          throw Exception('Quantité de prise invalide.');
        }

        final stock =
            (medicaments.first['stock_actuel'] as num).toDouble();

        if (stock < quantite) {
          throw Exception('Stock insuffisant. Disponible : $stock');
        }

        await txn.update(
          'medicament',
          {
            'stock_actuel': stock - quantite,
            ..._syncData(),
          },
          where: 'id = ? AND user_id = ?',
          whereArgs: [medicamentId, _userId],
        );

        await txn.insert('stock_mouvement', {
          'medicament_id': medicamentId,
          'type': 'retrait',
          'quantite': quantite,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Prise de médicament effectuée',
          'traitement_id': traitementId,
          'prise_id': priseId,
          ..._syncData(),
        });

        stockDeducted = 1;
      }

      if (ancienStatut == 'prise' &&
          statut != 'prise' &&
          stockDeducted == 1) {
        await txn.rawUpdate('''
          UPDATE medicament
          SET stock_actuel = stock_actuel + ?,
              sync_status = 'pending',
              updated_at = ?
          WHERE id = ? AND user_id = ?
        ''', [
          quantite,
          DateTime.now().toIso8601String(),
          medicamentId,
          _userId,
        ]);

        await txn.insert('stock_mouvement', {
          'medicament_id': medicamentId,
          'type': 'ajout',
          'quantite': quantite,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Annulation de prise : stock restitué',
          'traitement_id': traitementId,
          'prise_id': priseId,
          ..._syncData(),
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
          ..._syncData(),
        },
        where: 'id = ? AND user_id = ?',
        whereArgs: [priseId, _userId],
      );
    });

    await StockNotificationService.refreshAll();

    try {
      final sync = SyncService();

      await sync.synchroniserMedicaments();
      await sync.synchroniserPrisesPlanifiees();
      await sync.synchroniserStockMouvements();

      print('Prise $priseId synchronisée avec Supabase.');
    } catch (e) {
      print('Erreur synchronisation prise $priseId : $e');
    }
  }

  // Arrêter un traitement et synchroniser les changements avec Supabase.
  Future<void> arreter(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final result = await txn.update(
        'traitement',
        {
          'actif': 0,
          ..._syncData(),
        },
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [id, _userId],
      );

      if (result == 0) {
        throw Exception('Traitement introuvable.');
      }

      await txn.update(
        'prise_planifiee',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: '''
          traitement_id = ?
          AND user_id = ?
          AND statut = 'planifiee'
          AND date_heure > ?
          AND is_deleted = 0
        ''',
        whereArgs: [
          id,
          _userId,
          DateTime.now().toIso8601String(),
        ],
      );
    });

    await StockNotificationService.refreshAll();

    try {
      final sync = SyncService();

      await sync.synchroniserTraitements();
      await sync.synchroniserSuppressionsPrisesPlanifiees();

      print('Traitement $id arrêté et synchronisé avec Supabase.');
    } catch (e) {
      print('Erreur synchronisation arrêt traitement $id : $e');
      rethrow;
    }
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'traitement',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, _userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Traitement introuvable.');
      }

      final dejaSupprime =
          (rows.first['is_deleted'] as num).toInt() == 1;

      if (!dejaSupprime) {
        await txn.update(
          'traitement',
          {
            'is_deleted': 1,
            ..._syncData(),
          },
          where: 'id = ? AND user_id = ?',
          whereArgs: [id, _userId],
        );

        await txn.update(
          'prise_planifiee',
          {
            'is_deleted': 1,
            ..._syncData(),
          },
          where: 'traitement_id = ? AND user_id = ? AND is_deleted = 0',
          whereArgs: [id, _userId],
        );
      }
    });

    await StockNotificationService.refreshAll();

    await SyncService().synchroniserSuppressionsTraitements();
  }
}
