import '../domain/medicament.dart';
import '../services/stock_notification_service.dart';
import 'database_helper.dart';

class MedicamentRepository {
  Future<List<Medicament>> getAll() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      'medicament',
      orderBy: 'nom',
    );

    return rows.map(Medicament.fromMap).toList();
  }

  Future<Medicament?> getById(int id) async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      'medicament',
      where: 'id = ?',
      whereArgs: [id],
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

    return db.transaction((txn) async {
      final data = m.toMap()..remove('id');

      final id = await txn.insert('medicament', data);

      if (m.stockActuel > 0) {
        await txn.insert('stock_mouvement', {
          'medicament_id': id,
          'type': 'ajout',
          'quantite': m.stockActuel,
          'date_heure': DateTime.now().toIso8601String(),
          'description': 'Stock initial',
        });
      }

      return id;
    });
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
        where: 'id = ?',
        whereArgs: [m.id],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

      final ancienStock =
          (rows.first['stock_actuel'] as num).toDouble();

      await txn.update(
        'medicament',
        m.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [m.id],
      );

      final difference = m.stockActuel - ancienStock;

      if (difference.abs() > 0.000001) {
        final ajout = difference > 0;

        await txn.insert('stock_mouvement', {
          'medicament_id': m.id,
          'type': ajout ? 'ajout' : 'retrait',
          'quantite': difference.abs(),
          'date_heure': DateTime.now().toIso8601String(),
          'description': ajout
              ? 'Correction du stock depuis la modification'
              : 'Diminution du stock depuis la modification',
        });
      }
    });

    await StockNotificationService.refreshAll();
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'medicament',
      where: 'id = ?',
      whereArgs: [id],
    );

    await StockNotificationService.refreshAll();
  }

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
        where: 'id = ?',
        whereArgs: [medicamentId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw Exception('Médicament introuvable.');
      }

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
        'description': 'Ajout manuel du stock',
      });
    });

    await StockNotificationService.refreshAll();
  }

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
        where: 'id = ?',
        whereArgs: [medicamentId],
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
        {'stock_actuel': stock - quantite},
        where: 'id = ?',
        whereArgs: [medicamentId],
      );

      await txn.insert('stock_mouvement', {
        'medicament_id': medicamentId,
        'type': 'retrait',
        'quantite': quantite,
        'date_heure': DateTime.now().toIso8601String(),
        'description': 'Retrait manuel du stock',
      });
    });

    await StockNotificationService.refreshAll();
  }
}