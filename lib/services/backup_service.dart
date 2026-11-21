import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';

class BackupService {
  static Future<String> _getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('language') ?? 'fr';
  }

  static String _tr(
    String lang,
    String ar,
    String fr,
    String en,
  ) {
    switch (lang) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }

  // حذف ملفات SQLite الجانبية بعد إغلاق قاعدة البيانات
  static Future<void> _supprimerFichiersTemporaires(
    String path,
  ) async {
    for (final suffix in ['-wal', '-shm']) {
      final file = File('$path$suffix');

      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  // إنشاء نسخة احتياطية آمنة
  static Future<String> creerSauvegarde() async {
    final lang = await _getLanguage();

    final db = await DatabaseHelper.instance.database;
    final sourcePath = db.path;

    try {
      await db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } finally {
      await db.close();
      DatabaseHelper.instance.resetDatabase();
    }

    await _supprimerFichiersTemporaires(sourcePath);

    final source = File(sourcePath);

    if (!await source.exists()) {
      throw Exception(
        _tr(
          lang,
          'قاعدة البيانات غير موجودة',
          'Base de données introuvable',
          'Database not found',
        ),
      );
    }

    final directory = await getApplicationDocumentsDirectory();

    final backupDirectory = Directory(
      p.join(directory.path, 'sauvegardes'),
    );

    if (!await backupDirectory.exists()) {
      await backupDirectory.create(recursive: true);
    }

    final date = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');

    final backupPath = p.join(
      backupDirectory.path,
      'suivi_traitement_$date.db',
    );

    await source.copy(backupPath);

    await _verifierBase(backupPath);

    return backupPath;
  }

  // مشاركة النسخة الاحتياطية
  static Future<void> partagerSauvegarde() async {
    final lang = await _getLanguage();
    final path = await creerSauvegarde();

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: _tr(
          lang,
          'نسخة احتياطية من تطبيق متابعة العلاج',
          'Sauvegarde de Suivi Traitement',
          'Suivi Traitement backup',
        ),
      ),
    );
  }

  // التحقق من سلامة قاعدة البيانات
  static Future<void> _verifierBase(String path) async {
    final lang = await _getLanguage();
    final file = File(path);

    if (!await file.exists()) {
      throw Exception(
        _tr(
          lang,
          'الملف غير موجود',
          'Fichier introuvable',
          'File not found',
        ),
      );
    }

    if (await file.length() == 0) {
      throw Exception(
        _tr(
          lang,
          'ملف النسخة الاحتياطية فارغ',
          'Le fichier de sauvegarde est vide',
          'Backup file is empty',
        ),
      );
    }

    final db = await openDatabase(
      path,
      readOnly: true,
      singleInstance: false,
    );

    try {
      final integrity = await db.rawQuery(
        'PRAGMA integrity_check',
      );

      if (integrity.isEmpty ||
          integrity.first.values.first.toString() != 'ok') {
        throw Exception(
          _tr(
            lang,
            'ملف النسخة الاحتياطية غير صالح',
            'Fichier de sauvegarde invalide',
            'Invalid backup file',
          ),
        );
      }

      final version = await db.rawQuery(
        'PRAGMA user_version',
      );

      if (version.isEmpty ||
          version.first['user_version'].toString() != '8') {
        throw Exception(
          _tr(
            lang,
            'إصدار النسخة الاحتياطية غير متوافق',
            'Version de sauvegarde incompatible',
            'Incompatible backup version',
          ),
        );
      }

      final tables = await db.rawQuery('''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
      ''');

      final names = tables
          .map((table) => table['name'].toString())
          .toSet();

      const requiredTables = {
        'medicament',
        'traitement',
        'prise_planifiee',
        'profil',
        'stock_mouvement',
      };

      if (!names.containsAll(requiredTables)) {
        throw Exception(
          _tr(
            lang,
            'النسخة الاحتياطية لا تحتوي على جميع البيانات المطلوبة',
            'La sauvegarde ne contient pas toutes les données requises',
            'The backup does not contain all required data',
          ),
        );
      }
    } finally {
      await db.close();
    }
  }

  // استرجاع نسخة احتياطية
  static Future<void> restaurerSauvegarde() async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['db'],
    );

    if (result == null || result.path == null) {
      return;
    }

    final selectedFile = File(result.path!);

    if (!await selectedFile.exists()) {
      final lang = await _getLanguage();
      throw Exception(
        _tr(
          lang,
          'الملف غير موجود',
          'Fichier introuvable',
          'File not found',
        ),
      );
    }

    // التحقق من النسخة المختارة قبل أي تغيير
    await _verifierBase(selectedFile.path);

    final dbPath = await getDatabasesPath();

    final destination = File(
      p.join(dbPath, 'suivi_traitement.db'),
    );

    final temporary = File(
      '${destination.path}.restore_temp',
    );

    final ancienneBase = File(
      '${destination.path}.restore_old',
    );

    await temporary.parent.create(recursive: true);

    // إنشاء نسخة احتياطية من قاعدة البيانات الحالية
    await creerSauvegarde();

    try {
      // نسخ النسخة المختارة إلى ملف مؤقت
      await selectedFile.copy(temporary.path);

      // التحقق مرة ثانية من الملف المؤقت
      await _verifierBase(temporary.path);

      // حذف الملفات الجانبية بعد إغلاق قاعدة البيانات
      await _supprimerFichiersTemporaires(
        destination.path,
      );

      // حذف نسخة قديمة مؤقتة إن وجدت
      if (await ancienneBase.exists()) {
        await ancienneBase.delete();
      }

      // الاحتفاظ بالقاعدة الحالية قبل الاستبدال
      if (await destination.exists()) {
        await destination.rename(ancienneBase.path);
      }

      // تثبيت قاعدة البيانات الجديدة
      await temporary.rename(destination.path);

      // التأكد من سلامة القاعدة بعد الاستبدال
      await _verifierBase(destination.path);

      // حذف القاعدة القديمة بعد نجاح التحقق
      if (await ancienneBase.exists()) {
        await ancienneBase.delete();
      }

      await _supprimerFichiersTemporaires(
        destination.path,
      );

      // إعادة فتح القاعدة عند أول استعمال لاحق
      DatabaseHelper.instance.resetDatabase();
    } catch (e) {
      // حذف الملف الجديد إذا وقع خطأ
      if (await destination.exists() &&
          await ancienneBase.exists()) {
        await destination.delete();
      }

      // استرجاع القاعدة القديمة
      if (await ancienneBase.exists()) {
        await ancienneBase.rename(destination.path);
      }

      if (await temporary.exists()) {
        await temporary.delete();
      }

      await _supprimerFichiersTemporaires(
        destination.path,
      );

      DatabaseHelper.instance.resetDatabase();

      rethrow;
    }
  }
}