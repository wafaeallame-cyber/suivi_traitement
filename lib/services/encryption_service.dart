import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: false,
      migrateOnAlgorithmChange: true,
      migrateWithBackup: false,
    ),
  );

  static const String _keyName = 'database_encryption_key';
  static const String _databaseKeyName = 'sqlcipher_database_key';

  static final AesGcm _algorithm = AesGcm.with256bits();

  // مفتاح خاص بتشفير قاعدة البيانات على Android
  static Future<String> getDatabasePassword() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'SQLCipher is not supported on Web',
      );
    }

    final savedKey =
        await _storage.read(key: _databaseKeyName);

    if (savedKey != null) {
      return savedKey;
    }

    throw StateError(
      'Database encryption key not found. '
      'Refusing to generate a new key.',
    );
  }

  // مفتاح تشفير النصوص
  static Future<SecretKey> _getKey() async {
    final savedKey = await _storage.read(key: _keyName);

    if (savedKey == null) {
      throw StateError(
        'Text encryption key not found.',
      );
    }

    return SecretKey(base64Decode(savedKey));
  }

  static Future<String> encrypt(String text) async {
    final key = await _getKey();

    final secretBox = await _algorithm.encrypt(
      utf8.encode(text),
      secretKey: key,
    );

    return jsonEncode({
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    });
  }

  static Future<String> decrypt(String encryptedText) async {
    final key = await _getKey();

    final data = jsonDecode(encryptedText);

    final secretBox = SecretBox(
      base64Decode(data['cipherText']),
      nonce: base64Decode(data['nonce']),
      mac: Mac(base64Decode(data['mac'])),
    );

    final decrypted = await _algorithm.decrypt(
      secretBox,
      secretKey: key,
    );

    return utf8.decode(decrypted);
  }
}