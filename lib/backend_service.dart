import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'database/database_helper.dart';

class BackendService {
  static final BackendService _instance = BackendService._internal();
  Database? _database;
  bool _isInitialized = false;

  factory BackendService() => _instance;

  BackendService._internal();

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      String dbPath = await DatabasePath.getPath();
      print('BackendService: Database path: $dbPath');

      _database = await openDatabase(
        dbPath,
        version: 4,
        onCreate: (db, version) async {
          await _createTables(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          await _migrateDatabase(db, oldVersion);
        },
      );

      _isInitialized = true;
      print('BackendService: initialized successfully');
    } catch (e) {
      print('BackendService: Error initializing: $e');
      rethrow;
    }
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS aspirasi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_unik TEXT NOT NULL,
        nama_siswa TEXT NOT NULL,
        nis TEXT NOT NULL,
        kategori TEXT DEFAULT 'Lainnya',
        keluhan TEXT NOT NULL,
        isi_aspirasi TEXT NOT NULL,
        foto TEXT DEFAULT '',
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        status TEXT DEFAULT 'pending',
        feedback TEXT DEFAULT '',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    print('BackendService: aspirasi table created');
  }

  Future<void> _migrateDatabase(Database db, int oldVersion) async {
    print('BackendService: Migrating database from version $oldVersion');

    try {
      try {
        await db.query('aspirasi', columns: ['status'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN status TEXT DEFAULT "pending"',
        );
      }

      try {
        await db.query('aspirasi', columns: ['created_at'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN created_at DATETIME DEFAULT CURRENT_TIMESTAMP',
        );
      }

      try {
        await db.query('aspirasi', columns: ['nomor_unik'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN nomor_unik TEXT DEFAULT ""',
        );
      }

      try {
        await db.query('aspirasi', columns: ['kategori'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN kategori TEXT DEFAULT "Lainnya"',
        );
      }

      try {
        await db.query('aspirasi', columns: ['foto'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN foto TEXT DEFAULT ""',
        );
      }

      try {
        await db.query('aspirasi', columns: ['feedback'], limit: 1);
      } catch (e) {
        await db.execute(
          'ALTER TABLE aspirasi ADD COLUMN feedback TEXT DEFAULT ""',
        );
      }
    } catch (e) {
      print('BackendService: Migration error, recreating table: $e');
      await _recreateAspirasiTable(db);
    }
  }

  Future<void> _recreateAspirasiTable(Database db) async {
    try {
      final results = await db.query('aspirasi');
      final backupData = results
          .map((row) => Map<String, dynamic>.from(row))
          .toList();

      await db.execute('DROP TABLE IF EXISTS aspirasi');

      await db.execute('''
        CREATE TABLE aspirasi (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nomor_unik TEXT NOT NULL,
          nama_siswa TEXT NOT NULL,
          nis TEXT NOT NULL,
          kategori TEXT DEFAULT 'Lainnya',
          keluhan TEXT NOT NULL,
          isi_aspirasi TEXT NOT NULL,
          foto TEXT DEFAULT '',
          tanggal TEXT NOT NULL,
          waktu TEXT NOT NULL,
          status TEXT DEFAULT 'pending',
          feedback TEXT DEFAULT '',
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      for (final row in backupData) {
        final newRow = {
          'id': row['id'],
          'nomor_unik': row['nomor_unik'] ?? row['id']?.toString() ?? '',
          'nama_siswa': row['nama_siswa'] ?? row['nama'] ?? '',
          'nis': row['nis'] ?? '',
          'kategori': row['kategori'] ?? 'Lainnya',
          'keluhan': row['keluhan'] ?? '',
          'isi_aspirasi': row['isi_aspirasi'] ?? row['aspirasi'] ?? '',
          'foto': row['foto'] ?? '',
          'tanggal': row['tanggal'] ?? '',
          'waktu': row['waktu'] ?? '',
          'status': 'pending',
          'feedback': '',
          'created_at': DateTime.now().toIso8601String(),
        };
        await db.insert('aspirasi', newRow);
      }
    } catch (e) {
      print('BackendService: Error recreating table: $e');
    }
  }

  Future<bool> validateAdminLogin(String username, String password) async {
    if (!_isInitialized) await initialize();

    try {
      print('BackendService: Login attempt - Username: "$username"');

      // Use database for validation
      final isValid = await DatabaseHelper().validateAdminLogin(
        username,
        password,
      );

      print('BackendService: Login result: $isValid');
      return isValid;
    } catch (e) {
      print('BackendService: Error during login: $e');
      return false;
    }
  }

  Future<bool> submitAspirasi({
    required String nomorUnik,
    required String namaSiswa,
    required String nis,
    required String keluhan,
    required String isiAspirasi,
    required DateTime tanggal,
    required String waktu,
    String kategori = 'Lainnya',
    String fotoPath = '',
  }) async {
    if (!_isInitialized) await initialize();

    try {
      if (nomorUnik.isEmpty ||
          namaSiswa.isEmpty ||
          nis.isEmpty ||
          keluhan.isEmpty ||
          isiAspirasi.isEmpty ||
          waktu.isEmpty) {
        return false;
      }

      final db = _database!;

      final result = await db.insert('aspirasi', {
        'nomor_unik': nomorUnik,
        'nama_siswa': namaSiswa,
        'nis': nis,
        'kategori': kategori,
        'keluhan': keluhan,
        'isi_aspirasi': isiAspirasi,
        'foto': fotoPath,
        'tanggal':
            '${tanggal.year}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}',
        'waktu': waktu,
        'status': 'pending',
      });

      print('BackendService: Aspirasi submitted with id: $result');
      return result > 0;
    } catch (e) {
      print('BackendService: Error saving aspirasi: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllAspirasi() async {
    if (!_isInitialized) await initialize();

    try {
      final db = _database!;
      final results = await db.query('aspirasi', orderBy: 'created_at DESC');
      print('BackendService: Loaded ${results.length} aspirasi');
      return results;
    } catch (e) {
      print('BackendService: Error loading aspirasi: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getAspirasiByNomorUnik(String nomorUnik) async {
    if (!_isInitialized) await initialize();

    try {
      final db = _database!;
      final results = await db.query(
        'aspirasi',
        where: 'UPPER(nomor_unik) = UPPER(?)',
        whereArgs: [nomorUnik],
        limit: 1,
      );

      print(
        'BackendService: Searching for "$nomorUnik", found: ${results.length}',
      );
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      print('BackendService: Error loading aspirasi by nomor unik: $e');
      return null;
    }
  }

  Future<bool> updateStatus(int id, String status) async {
    if (!_isInitialized) await initialize();

    try {
      final db = _database!;
      final result = await db.update(
        'aspirasi',
        {'status': status},
        where: 'id = ?',
        whereArgs: [id],
      );
      return result > 0;
    } catch (e) {
      print('BackendService: Error updating status: $e');
      return false;
    }
  }

  Future<bool> deleteAspirasi(int id) async {
    if (!_isInitialized) await initialize();

    try {
      final db = _database!;
      final result = await db.delete(
        'aspirasi',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result > 0;
    } catch (e) {
      print('BackendService: Error deleting aspirasi: $e');
      return false;
    }
  }

  Future<bool> updateFeedback(int id, String feedback) async {
    if (!_isInitialized) await initialize();

    try {
      final db = _database!;
      final result = await db.update(
        'aspirasi',
        {'feedback': feedback},
        where: 'id = ?',
        whereArgs: [id],
      );
      print('BackendService: Feedback updated for id $id: $feedback');
      return result > 0;
    } catch (e) {
      print('BackendService: Error updating feedback: $e');
      return false;
    }
  }
}
