
import '../domain/medicament.dart';
import '../services/stock_notification_service.dart';
import '../services/sync_service.dart';
import 'database_helper.dart';

class MedicamentRepository {
  String get _userId => DatabaseHelper.instance.currentUserId;

  Map<String, dynamic> _syncData() => {
        'user_id': _userId,
        'sync_status': 'pending',
        'updated_at': DateTime.now().toIso8601String(),
      };

  Future<List<Medicament>> getAll() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      'medicament',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [_userId],
      orderBy: 'nom',
    );

    return rows.map(Medicament.fromMap).toList();
  }

  Future<Medicament?> getById(int id) async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      'medicament',
      where: 'id = ? AND user_id = ? AND is_deleted = 0',
      whereArgs: [id, _userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Medicament.fromMap(rows.first);
  }

  Future<int> add(Medicament m) async {
    if (!m.stockActuel.isFinite || m.stockActuel < 0) {
      throw ArgumentError('Stock initial invalide.');
    }

    final db = await DatabaseHelper.instance.database;

    final id = await db.transaction((txn) async {
      final data = m.toMap()
        ..remove('id')
        ..addAll(_syncData());

      final id = await txn.insert('medicament', data);

      if (m.stockActuel > 0) {
        await txn.insert('stock_mouvement', {
          'medicament_id': id,
          'type': 'ajout',
          'quantite': m.stockActuel,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Stock initial',
          ..._syncData(),
        });
      }

      return id;
    });

    await StockNotificationService.refreshAll();
    return id;
  }

  Future<void> update(Medicament m) async {
    if (m.id == null) {
      throw ArgumentError('Identifiant du médicament manquant.');
    }

    if (!m.stockActuel.isFinite || m.stockActuel < 0) {
      throw ArgumentError('Stock invalide.');
    }

    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'medicament',
        columns: ['stock_actuel'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [m.id, _userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final ancienStock =
          (rows.first['stock_actuel'] as num).toDouble();

      final data = m.toMap()
        ..remove('id')
        ..addAll(_syncData());

      await txn.update(
        'medicament',
        data,
        where: 'id = ? AND user_id = ?',
        whereArgs: [m.id, _userId],
      );

      final difference = m.stockActuel - ancienStock;

      if (difference.abs() > 0.000001) {
        await txn.insert('stock_mouvement', {
          'medicament_id': m.id,
          'type': difference > 0 ? 'ajout' : 'retrait',
          'quantite': difference.abs(),
          'date_heure': DateTime.now().toIso8601String(),
          'description': difference > 0
              ? 'Correction du stock depuis la modification'
              : 'Diminution du stock depuis la modification',
          ..._syncData(),
        });
      }
    });

    await StockNotificationService.refreshAll();
  }

  // =========================
  // SUPPRESSION MEDICAMENT
  // =========================

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    final userId = _userId;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'medicament',
        columns: ['id'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [id, userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      // Supprimer logiquement les traitements associés.
      await txn.update(
        'traitement',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: 'medicament_id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );

      // Supprimer logiquement les prises de ces traitements.
      await txn.rawUpdate(
        '''
        UPDATE prise_planifiee
        SET is_deleted = 1,
            sync_status = 'pending',
            updated_at = ?
        WHERE user_id = ?
          AND traitement_id IN (
            SELECT id FROM traitement
            WHERE medicament_id = ? AND user_id = ?
          )
        ''',
        [
          DateTime.now().toIso8601String(),
          userId,
          id,
          userId,
        ],
      );

      // Supprimer logiquement les mouvements de stock.
      await txn.update(
        'stock_mouvement',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: 'medicament_id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );

      // Enfin, supprimer logiquement le médicament.
      await txn.update(
        'medicament',
        {
          'is_deleted': 1,
          ..._syncData(),
        },
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );
    });

    await StockNotificationService.refreshAll();

    // Synchronisation avec Supabase.
    try {
      await SyncService().synchroniserSuppressionsMedicaments();
    } catch (e) {
      // Les données locales restent conservées.
      // La synchronisation pourra être réessayée.
      print('Erreur synchronisation suppression: $e');
    }
  }

  // =========================
  // AJOUT STOCK
  // =========================

  Future<void> ajouterStock(
    int medicamentId,
    double quantite,
  ) async {
    if (!quantite.isFinite || quantite <= 0) {
      throw ArgumentError('La quantité doit être positive.');
    }

    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'medicament',
        columns: ['id'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [medicamentId, _userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      await txn.rawUpdate(
        '''
        UPDATE medicament
        SET stock_actuel = stock_actuel + ?,
            sync_status = 'pending',
            updated_at = ?
        WHERE id = ? AND user_id = ?
        ''',
        [
          quantite,
          DateTime.now().toIso8601String(),
          medicamentId,
          _userId,
        ],
      );

      await txn.insert('stock_mouvement', {
        'medicament_id': medicamentId,
        'type': 'ajout',
        'quantite': quantite,
        'date_heure': DateTime.now().toIso8601String(),
        'description': 'Ajout manuel du stock',
        ..._syncData(),
      });
    });

    await StockNotificationService.refreshAll();
  }

  // =========================
  // RETRAIT STOCK
  // =========================

  Future<void> retirerStock(
    int medicamentId,
    double quantite,
  ) async {
    if (!quantite.isFinite || quantite <= 0) {
      throw ArgumentError('La quantité doit être positive.');
    }

    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'medicament',
        columns: ['stock_actuel'],
        where: 'id = ? AND user_id = ? AND is_deleted = 0',
        whereArgs: [medicamentId, _userId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final stock =
          (rows.first['stock_actuel'] as num).toDouble();

      if (stock < quantite) {
        throw Exception('Stock insuffisant.');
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
        'description': 'Retrait manuel du stock',
        ..._syncData(),
      });
    });

    await StockNotificationService.refreshAll();
  }
}
