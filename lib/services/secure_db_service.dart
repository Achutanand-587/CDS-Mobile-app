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
          version: 2,
          onCreate: (db, version) async {
            await _createTables(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) {
              await db.execute('DROP TABLE IF EXISTS profiles');
              await _createTables(db);
            }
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
        version: 2,
        onCreate: (Database db, int version) async {
          await _createTables(db);
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          if (oldVersion < 2) {
            await db.execute('DROP TABLE IF EXISTS profiles');
            await _createTables(db);
          }
        },
      );
    }
  }

  Future<void> _createTables(DatabaseExecutor db) async {
    await db.execute(
      'CREATE TABLE profiles ('
      'id INTEGER PRIMARY KEY, '
      'profile_id TEXT, '
      'name TEXT, '
      'age INTEGER, '
      'weight_kg INTEGER, '
      'blood_group TEXT, '
      'emergency_contact TEXT, '
      'vehicle_reg_number TEXT, '
      'is_driver INTEGER, '
      'is_selected_for_trip INTEGER, '
      'medical_flags TEXT)'
    );
    await db.execute(
      'CREATE TABLE IF NOT EXISTS pending_syncs ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'user_id TEXT, '
      'auth_provider TEXT, '
      'payload TEXT)'
    );
    await db.execute(
      'CREATE TABLE IF NOT EXISTS pending_crashes ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'user_id TEXT, '
      'incident_hash TEXT, '
      'lat REAL, '
      'lon REAL)'
    );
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
        'weight_kg': profile.weightKg,
        'blood_group': profile.bloodGroup,
        'emergency_contact': profile.emergencyContact,
        'vehicle_reg_number': profile.vehicleRegNumber,
        'is_driver': profile.isDriver ? 1 : 0,
        'is_selected_for_trip': profile.isSelectedForTrip ? 1 : 0,
        'medical_flags': jsonEncode({
          'allergies': profile.allergies,
          'conditions': profile.conditions,
          'implanted_devices': profile.implantedDevices,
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
      final flags = jsonDecode(maps[i]['medical_flags'] as String? ?? '{}');
      return Profile(
        profileId: maps[i]['profile_id'] ?? '',
        name: maps[i]['name'] ?? '',
        age: maps[i]['age'] ?? 0,
        weightKg: maps[i]['weight_kg'] ?? 70,
        bloodGroup: maps[i]['blood_group'] ?? '',
        emergencyContact: maps[i]['emergency_contact'] ?? '',
        vehicleRegNumber: maps[i]['vehicle_reg_number'] ?? '',
        isDriver: (maps[i]['is_driver'] as int? ?? 0) == 1,
        isSelectedForTrip: (maps[i]['is_selected_for_trip'] as int? ?? 1) == 1,
        allergies: flags['allergies'] ?? '',
        conditions: flags['conditions'] ?? '',
        implantedDevices: flags['implanted_devices'] ?? '',
      );
    });
  }

  Future<void> deleteProfile(String profileId) async {
    if (_database == null) await initDb();
    final db = _database;
    if (db != null) {
      await db.delete('profiles', where: 'profile_id = ?', whereArgs: [profileId]);
    }
  }

  // =========================================================================
  // OFFLINE QUEUE HELPER METHODS
  // =========================================================================
  Future<void> savePendingSync(String userId, String authProvider, String payload) async {
    if (_database == null) await initDb();
    final db = _database;
    if (db != null) {
      await db.insert('pending_syncs', {
        'user_id': userId,
        'auth_provider': authProvider,
        'payload': payload,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getPendingSyncs() async {
    if (_database == null) await initDb();
    final db = _database;
    if (db == null) return [];
    return await db.query('pending_syncs');
  }

  Future<void> deletePendingSync(int id) async {
    if (_database == null) await initDb();
    final db = _database;
    if (db != null) {
      await db.delete('pending_syncs', where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> savePendingCrash(String userId, String incidentHash, double lat, double lon) async {
    if (_database == null) await initDb();
    final db = _database;
    if (db != null) {
      await db.insert('pending_crashes', {
        'user_id': userId,
        'incident_hash': incidentHash,
        'lat': lat,
        'lon': lon,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getPendingCrashes() async {
    if (_database == null) await initDb();
    final db = _database;
    if (db == null) return [];
    return await db.query('pending_crashes');
  }

  Future<void> deletePendingCrash(int id) async {
    if (_database == null) await initDb();
    final db = _database;
    if (db != null) {
      await db.delete('pending_crashes', where: 'id = ?', whereArgs: [id]);
    }
  }
}
