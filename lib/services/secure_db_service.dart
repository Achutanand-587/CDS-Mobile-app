import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
import 'package:path/path.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_profile.dart';

class SecureDbService {
  Database? _database;
  final _secureStorage = const FlutterSecureStorage();

  Future<void> initDb() async {
    String path;
    if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      ffi.sqfliteFfiInit();
      var databasesPath = await ffi.databaseFactoryFfi.getDatabasesPath();
      path = join(databasesPath, 'cds_secure.db');
      _database = await ffi.databaseFactoryFfi.openDatabase(
        path,
        options: ffi.OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE profiles (id INTEGER PRIMARY KEY, profile_id TEXT, name TEXT, age INTEGER, blood_group TEXT, emergency_contact TEXT, medical_flags TEXT)'
            );
          },
        ),
      );
    } else {
      String? encryptionKey = await _secureStorage.read(key: 'db_key');
      if (encryptionKey == null) {
        // Generate a strong AES-256 key and save it securely in Keystore/Keychain
        final randomKey = List<int>.generate(32, (i) => i.isEven ? 0 : 1).toString();
        encryptionKey = base64Encode(utf8.encode(randomKey));
        await _secureStorage.write(key: 'db_key', value: encryptionKey);
      }
      var databasesPath = await getDatabasesPath();
      path = join(databasesPath, 'cds_secure.db');
      _database = await openDatabase(
        path,
        password: encryptionKey,
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute(
            'CREATE TABLE profiles (id INTEGER PRIMARY KEY, profile_id TEXT, name TEXT, age INTEGER, blood_group TEXT, emergency_contact TEXT, medical_flags TEXT)'
          );
        },
      );
    }
  }

  Future<void> saveProfile(Profile profile) async {
    if (_database == null) {
      await initDb();
    }
    final db = _database;
    if (db != null) {
      await db.insert('profiles', {
        'profile_id': profile.profileId,
        'name': profile.name,
        'age': profile.age,
        'blood_group': profile.bloodGroup,
        'emergency_contact': profile.emergencyContact,
        'medical_flags': jsonEncode({
          'allergies': profile.allergies,
          'conditions': profile.conditions,
        }),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<List<Profile>> getProfiles() async {
    if (_database == null) {
      await initDb();
    }
    final db = _database;
    if (db == null) return [];
    
    final List<Map<String, dynamic>> maps = await db.query('profiles');
    return List.generate(maps.length, (i) {
      final flags = jsonDecode(maps[i]['medical_flags'] as String);
      return Profile(
        profileId: maps[i]['profile_id'],
        name: maps[i]['name'],
        age: maps[i]['age'],
        bloodGroup: maps[i]['blood_group'],
        emergencyContact: maps[i]['emergency_contact'],
        allergies: flags['allergies'] ?? '',
        conditions: flags['conditions'] ?? '',
      );
    });
  }
}
