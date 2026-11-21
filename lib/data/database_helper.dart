import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  void resetDatabase() {
    _db = null;
  }

  Future<Database> _init() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'suivi_traitement.db');

    final onConfigure = (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    };

    final onCreate = (db, version) async {
      await _createMedicament(db);
      await _createTraitement(
        db,
        includePriseReelle: true,
      );
      await _createProfil(db);
      await _createStockMouvement(db);
      await _createIndexes(db);
    };

    final onUpgrade = (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await _createTraitement(db);
      }

      if (oldVersion < 3) {
        await db.execute(
          'ALTER TABLE prise_planifiee ADD COLUMN prise_reelle TEXT',
        );
      }

      if (oldVersion < 4) {
        await _createProfil(db);
      }

      if (oldVersion < 5) {
        await db.execute(
          'ALTER TABLE profil ADD COLUMN telephone TEXT',
        );
        await db.execute(
          'ALTER TABLE profil ADD COLUMN sexe TEXT',
        );
        await db.execute(
          'ALTER TABLE profil ADD COLUMN photo TEXT',
        );
      }

      if (oldVersion < 6) {
        await db.execute(
          'ALTER TABLE medicament ADD COLUMN stock_actuel REAL NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE medicament ADD COLUMN seuil_alerte REAL NOT NULL DEFAULT 5',
        );
        await db.execute(
          "ALTER TABLE medicament ADD COLUMN unite TEXT NOT NULL DEFAULT 'comprimé'",
        );
        await db.execute(
          'ALTER TABLE medicament ADD COLUMN date_peremption TEXT',
        );
        await db.execute(
          'ALTER TABLE medicament ADD COLUMN image_path TEXT',
        );
        await db.execute(
          "ALTER TABLE medicament ADD COLUMN notes TEXT NOT NULL DEFAULT ''",
        );
      }

      if (oldVersion < 7) {
        await db.execute(
          'ALTER TABLE traitement ADD COLUMN quantite_par_prise REAL NOT NULL DEFAULT 1',
        );
        await db.execute(
          'ALTER TABLE prise_planifiee ADD COLUMN stock_deducted INTEGER NOT NULL DEFAULT 0',
        );
      }

      if (oldVersion < 8) {
        await _createStockMouvement(db);
      }

      if (oldVersion < 9) {
        await _createIndexes(db);
      }
    };

    return openDatabase(
      path,
      version: 9,
      onConfigure: onConfigure,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
    );
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_prise_traitement_statut_date
      ON prise_planifiee(traitement_id, statut, date_heure)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_traitement_medicament_actif
      ON traitement(medicament_id, actif)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_stock_mouvement_medicament_date
      ON stock_mouvement(medicament_id, date_heure)
    ''');
  }

  Future<void> _createMedicament(Database db) async {
    await db.execute('''
      CREATE TABLE medicament (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        forme TEXT,
        dosage TEXT,
        stock_actuel REAL NOT NULL DEFAULT 0,
        seuil_alerte REAL NOT NULL DEFAULT 5,
        unite TEXT NOT NULL DEFAULT 'comprimé',
        date_peremption TEXT,
        image_path TEXT,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _createTraitement(
    Database db, {
    bool includePriseReelle = false,
  }) async {
    await db.execute('''
      CREATE TABLE traitement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicament_id INTEGER NOT NULL,
        dose TEXT NOT NULL,
        quantite_par_prise REAL NOT NULL DEFAULT 1,
        horaires TEXT NOT NULL,
        date_debut TEXT NOT NULL,
        duree_jours INTEGER NOT NULL,
        repas TEXT NOT NULL DEFAULT 'indifferent',
        actif INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (medicament_id)
          REFERENCES medicament(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE prise_planifiee (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        traitement_id INTEGER NOT NULL,
        date_heure TEXT NOT NULL,
        statut TEXT NOT NULL DEFAULT 'planifiee',
        ${includePriseReelle ? 'prise_reelle TEXT,' : ''}
        stock_deducted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (traitement_id)
          REFERENCES traitement(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _createProfil(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS profil (
        id INTEGER PRIMARY KEY,
        prenom TEXT,
        nom TEXT,
        email TEXT,
        date_naissance TEXT,
        telephone TEXT,
        sexe TEXT,
        photo TEXT
      )
    ''');
  }

  Future<void> _createStockMouvement(Database db) async {
    await db.execute('''
      CREATE TABLE stock_mouvement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicament_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantite REAL NOT NULL,
        date_heure TEXT NOT NULL,
        description TEXT,
        traitement_id INTEGER,
        prise_id INTEGER,
        FOREIGN KEY (medicament_id)
          REFERENCES medicament(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> enregistrerProfil(
    Map<String, dynamic> profil,
  ) async {
    final db = await database;

    await db.insert(
      'profil',
      {
        'id': 1,
        ...profil,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getProfil() async {
    final db = await database;

    final result = await db.query(
      'profil',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }
}