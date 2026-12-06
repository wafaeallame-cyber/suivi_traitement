
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/database_helper.dart';

class SyncService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> verifierMedicamentsLocaux() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT id, nom, user_id FROM medicament ORDER BY id ASC',
    );

    print('===== VERIFICATION MEDICAMENTS =====');

    for (final row in rows) {
      final lie = row['user_id'] == user.id;
      print(
        'ID: ${row['id']} | Nom: ${row['nom']} | '
        'User ID: ${row['user_id']} | Etat: ${lie ? 'LIE' : 'NON LIE'}',
      );
    }

    print('===== FIN VERIFICATION =====');
  }

  // =========================
  // SUPPRESSION MEDICAMENTS
  // =========================

  Future<void> synchroniserSuppressionsMedicaments() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    final medicaments = await db.query(
      'medicament',
      where: "user_id = ? AND is_deleted = 1 AND sync_status = 'pending'",
      whereArgs: [user.id],
    );

    for (final medicament in medicaments) {
      final localId = medicament['id'] as int;
      final supabaseId = medicament['supabase_id'] as int?;

      try {
        if (supabaseId != null) {
          final result = await _supabase
              .from('medicaments')
              .delete()
              .eq('id', supabaseId)
              .eq('user_id', user.id)
              .select('id');

          if (result.isEmpty) {
            throw Exception(
              'Suppression Supabase non confirmée : $supabaseId',
            );
          }
        }

        await db.transaction((txn) async {
          await txn.update(
            'traitement',
            {'sync_status': 'synced'},
            where: 'medicament_id = ? AND user_id = ? AND is_deleted = 1',
            whereArgs: [localId, user.id],
          );

          await txn.rawUpdate(
            '''
            UPDATE prise_planifiee
            SET sync_status = 'synced'
            WHERE user_id = ?
              AND is_deleted = 1
              AND traitement_id IN (
                SELECT id FROM traitement
                WHERE medicament_id = ? AND user_id = ?
              )
            ''',
            [user.id, localId, user.id],
          );

          await txn.update(
            'stock_mouvement',
            {'sync_status': 'synced'},
            where: 'medicament_id = ? AND user_id = ? AND is_deleted = 1',
            whereArgs: [localId, user.id],
          );

          await txn.update(
            'medicament',
            {'sync_status': 'synced'},
            where: 'id = ? AND user_id = ?',
            whereArgs: [localId, user.id],
          );
        });

        print('Médicament $localId supprimé de Supabase.');
      } catch (e) {
        print('Erreur suppression médicament $localId: $e');
        rethrow;
      }
    }
  }

  // =========================
  // SYNCHRONISATION MEDICAMENTS
  // =========================

  Future<void> synchroniserMedicaments() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    final medicaments = await db.query(
      'medicament',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [user.id],
      orderBy: 'id ASC',
    );

    for (final medicament in medicaments) {
      final localId = medicament['id'] as int;
      final supabaseId = medicament['supabase_id'] as int?;

      final data = <String, dynamic>{
        'user_id': user.id,
        'nom': medicament['nom'],
        'forme': medicament['forme'],
        'dosage': medicament['dosage'],
        'stock_actuel': medicament['stock_actuel'],
        'seuil_alerte': medicament['seuil_alerte'],
        'unite': medicament['unite'],
        'date_peremption': medicament['date_peremption'],
        'image_path': medicament['image_path'],
        'notes': medicament['notes'],
      };

      if (supabaseId == null) {
        final inserted = await _supabase
            .from('medicaments')
            .insert(data)
            .select('id')
            .single();

        await db.update(
          'medicament',
          {
            'supabase_id': inserted['id'],
            'sync_status': 'synced',
          },
          where: 'id = ? AND user_id = ?',
          whereArgs: [localId, user.id],
        );
      } else {
        await _supabase
            .from('medicaments')
            .update(data)
            .eq('id', supabaseId)
            .eq('user_id', user.id);

        await db.update(
          'medicament',
          {'sync_status': 'synced'},
          where: 'id = ? AND user_id = ?',
          whereArgs: [localId, user.id],
        );
      }
    }

    await synchroniserSuppressionsMedicaments();

    print('Synchronisation médicaments terminée.');
  }

  // =========================
  // SYNCHRONISATION TRAITEMENTS
  // =========================

  Future<void> synchroniserTraitements() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    await synchroniserSuppressionsTraitements();

    final traitements = await db.rawQuery('''
      SELECT
        t.*,
        m.supabase_id AS medicament_supabase_id
      FROM traitement t
      INNER JOIN medicament m ON m.id = t.medicament_id
      WHERE m.user_id = ?
        AND m.is_deleted = 0
        AND t.is_deleted = 0
      ORDER BY t.id ASC
    ''', [user.id]);

    print('===== SYNCHRONISATION TRAITEMENTS =====');

    for (final traitement in traitements) {
      final localId = traitement['id'] as int;
      final medicamentId =
          traitement['medicament_supabase_id'] as int?;

      if (medicamentId == null) {
        print('Traitement $localId ignoré : médicament non synchronisé.');
        continue;
      }

      final traitementUserId = traitement['user_id'];
      if (traitementUserId != null &&
          traitementUserId != user.id) {
        continue;
      }

      final horaires = (traitement['horaires'] as String)
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final data = <String, dynamic>{
        'user_id': user.id,
        'medicament_id': medicamentId,
        'dose': traitement['dose'],
        'quantite_par_prise': traitement['quantite_par_prise'],
        'horaires': horaires,
        'date_debut':
            traitement['date_debut'].toString().split('T').first,
        'duree_jours': traitement['duree_jours'],
        'repas': traitement['repas'],
        'actif': (traitement['actif'] as num) == 1,
      };

      final supabaseId = traitement['supabase_id'] as int?;

      if (supabaseId == null) {
        final inserted = await _supabase
            .from('traitements')
            .insert(data)
            .select('id')
            .single();

        await db.update(
          'traitement',
          {
            'user_id': user.id,
            'supabase_id': inserted['id'],
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      } else {
        await _supabase
            .from('traitements')
            .update(data)
            .eq('id', supabaseId)
            .eq('user_id', user.id);

        await db.update(
          'traitement',
          {
            'user_id': user.id,
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      }

      print('Traitement $localId synchronisé.');
    }

    print('===== FIN SYNCHRONISATION TRAITEMENTS =====');
  }

  // =========================
  // SUPPRESSION TRAITEMENTS
  // =========================

  Future<void> synchroniserSuppressionsTraitements() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    final traitements = await db.query(
      'traitement',
      where: '''
        user_id = ?
        AND is_deleted = 1
        AND sync_status = 'pending'
      ''',
      whereArgs: [user.id],
    );

    print('===== SUPPRESSION TRAITEMENTS =====');

    for (final traitement in traitements) {
      final localId = traitement['id'] as int;
      final supabaseId = traitement['supabase_id'] as int?;

      try {
        if (supabaseId != null) {
          final prises = await db.query(
            'prise_planifiee',
            columns: ['supabase_id'],
            where: '''
              traitement_id = ?
              AND user_id = ?
              AND is_deleted = 1
              AND supabase_id IS NOT NULL
            ''',
            whereArgs: [localId, user.id],
          );

          for (final prise in prises) {
            final priseSupabaseId = prise['supabase_id'] as int?;

            if (priseSupabaseId != null) {
              await _supabase
                  .from('prises_planifiees')
                  .delete()
                  .eq('id', priseSupabaseId)
                  .eq('user_id', user.id);
            }
          }

          final result = await _supabase
              .from('traitements')
              .delete()
              .eq('id', supabaseId)
              .eq('user_id', user.id)
              .select('id');

          if (result.isEmpty) {
            throw Exception(
              'Suppression Supabase non confirmée : $supabaseId',
            );
          }
        }

        await db.transaction((txn) async {
          await txn.update(
            'prise_planifiee',
            {'sync_status': 'synced'},
            where: 'traitement_id = ? AND user_id = ? AND is_deleted = 1',
            whereArgs: [localId, user.id],
          );

          await txn.update(
            'traitement',
            {'sync_status': 'synced'},
            where: 'id = ? AND user_id = ?',
            whereArgs: [localId, user.id],
          );
        });

        print('Traitement $localId supprimé de Supabase.');
      } catch (e) {
        print('Erreur suppression traitement $localId : $e');
        rethrow;
      }
    }

    print('===== FIN SUPPRESSION TRAITEMENTS =====');
  }

  // =========================
  // SUPPRESSION PRISES
  // =========================

  Future<void> synchroniserSuppressionsPrisesPlanifiees() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    final prises = await db.query(
      'prise_planifiee',
      where: '''
        user_id = ?
        AND is_deleted = 1
        AND sync_status = 'pending'
      ''',
      whereArgs: [user.id],
    );

    for (final prise in prises) {
      final localId = (prise['id'] as num).toInt();
      final supabaseId = prise['supabase_id'] as int?;

      try {
        if (supabaseId != null) {
          await _supabase
              .from('prises_planifiees')
              .delete()
              .eq('id', supabaseId)
              .eq('user_id', user.id);
        }

        await db.update(
          'prise_planifiee',
          {'sync_status': 'synced'},
          where: 'id = ? AND user_id = ?',
          whereArgs: [localId, user.id],
        );

        print('Prise $localId supprimée de Supabase.');
      } catch (e) {
        print('Erreur suppression prise $localId : $e');
        rethrow;
      }
    }
  }

  // =========================
  // SYNCHRONISATION PRISES
  // =========================

  Future<void> synchroniserPrisesPlanifiees() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    // Supprimer d'abord les prises marquées comme supprimées.
    await synchroniserSuppressionsPrisesPlanifiees();

    final prises = await db.rawQuery('''
      SELECT
        p.*,
        t.supabase_id AS traitement_supabase_id
      FROM prise_planifiee p
      INNER JOIN traitement t ON t.id = p.traitement_id
      WHERE t.user_id = ?
        AND t.is_deleted = 0
        AND p.is_deleted = 0
      ORDER BY p.id ASC
    ''', [user.id]);

    print('===== SYNCHRONISATION PRISES =====');

    for (final prise in prises) {
      final localId = prise['id'] as int;
      final traitementId =
          prise['traitement_supabase_id'] as int?;

      if (traitementId == null) {
        print('Prise $localId ignorée : traitement non synchronisé.');
        continue;
      }

      final priseUserId = prise['user_id'];
      if (priseUserId != null && priseUserId != user.id) {
        continue;
      }

      final stockDeducted = prise['stock_deducted'];
      final stockDeductedBool =
          stockDeducted == true || stockDeducted == 1;

      final data = <String, dynamic>{
        'user_id': user.id,
        'traitement_id': traitementId,
        'date_heure': prise['date_heure'],
        'statut': prise['statut'],
        'prise_reelle': prise['prise_reelle'],
        'stock_deducted': stockDeductedBool,
      };

      final supabaseId = prise['supabase_id'] as int?;

      if (supabaseId == null) {
        final inserted = await _supabase
            .from('prises_planifiees')
            .insert(data)
            .select('id')
            .single();

        await db.update(
          'prise_planifiee',
          {
            'user_id': user.id,
            'supabase_id': inserted['id'],
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      } else {
        await _supabase
            .from('prises_planifiees')
            .update(data)
            .eq('id', supabaseId)
            .eq('user_id', user.id);

        await db.update(
          'prise_planifiee',
          {
            'user_id': user.id,
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      }

      print('Prise $localId synchronisée.');
    }

    print('===== FIN SYNCHRONISATION PRISES =====');
  }

  // =========================
  // SYNCHRONISATION MOUVEMENTS STOCK
  // =========================

  Future<void> synchroniserStockMouvements() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    final db = await _dbHelper.database;

    final mouvements = await db.rawQuery('''
      SELECT
        sm.*,
        m.supabase_id AS medicament_supabase_id,
        t.supabase_id AS traitement_supabase_id,
        p.supabase_id AS prise_supabase_id
      FROM stock_mouvement sm
      INNER JOIN medicament m
        ON m.id = sm.medicament_id
      LEFT JOIN traitement t
        ON t.id = sm.traitement_id
      LEFT JOIN prise_planifiee p
        ON p.id = sm.prise_id
      WHERE m.user_id = ?
        AND m.is_deleted = 0
        AND sm.is_deleted = 0
      ORDER BY sm.id ASC
    ''', [user.id]);

    print('===== SYNCHRONISATION MOUVEMENTS STOCK =====');

    for (final mouvement in mouvements) {
      final localId = mouvement['id'] as int;

      final medicamentId =
          mouvement['medicament_supabase_id'] as int?;

      final traitementLocalId = mouvement['traitement_id'];
      final priseLocalId = mouvement['prise_id'];

      final traitementId =
          mouvement['traitement_supabase_id'] as int?;

      final priseId =
          mouvement['prise_supabase_id'] as int?;

      if (medicamentId == null) continue;

      if (traitementLocalId != null && traitementId == null) {
        continue;
      }

      if (priseLocalId != null && priseId == null) {
        continue;
      }

      final mouvementUserId = mouvement['user_id'];
      if (mouvementUserId != null &&
          mouvementUserId != user.id) {
        continue;
      }

      final data = <String, dynamic>{
        'user_id': user.id,
        'medicament_id': medicamentId,
        'type': mouvement['type'],
        'quantite': mouvement['quantite'],
        'date_heure': mouvement['date_heure'],
        'description': mouvement['description'],
        'traitement_id': traitementId,
        'prise_id': priseId,
      };

      final supabaseId = mouvement['supabase_id'] as int?;

      if (supabaseId == null) {
        final inserted = await _supabase
            .from('stock_mouvements')
            .insert(data)
            .select('id')
            .single();

        await db.update(
          'stock_mouvement',
          {
            'user_id': user.id,
            'supabase_id': inserted['id'],
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      } else {
        await _supabase
            .from('stock_mouvements')
            .update(data)
            .eq('id', supabaseId)
            .eq('user_id', user.id);

        await db.update(
          'stock_mouvement',
          {
            'user_id': user.id,
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [localId],
        );
      }

      print('Mouvement $localId synchronisé.');
    }

    print('===== FIN SYNCHRONISATION MOUVEMENTS STOCK =====');
  }
}
