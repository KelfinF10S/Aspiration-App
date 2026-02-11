import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

class DatabasePath {
  static String? _path;

  static Future<String> getPath() async {
    if (_path != null) return _path!;

    if (kIsWeb) {
      _path = 'app.db';
    } else if (Platform.isAndroid || Platform.isIOS) {
      _path = join(await getDatabasesPath(), 'app.db');
    } else {
      _path = join(await getDatabasesPath(), 'app.db');
    }

    print('Shared database path: $_path');
    return _path!;
  }
}

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await DatabasePath.getPath();

    return await openDatabase(
      dbPath,
      version: 4,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _migrateDatabase(db, oldVersion);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE aspirasi(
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
    print('DatabaseHelper: aspirasi table created');

    // Create admin table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS admin(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        nama_admin TEXT DEFAULT 'Admin',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    print('DatabaseHelper: admin table created');

    // Insert default admin if not exists
    await _insertDefaultAdmin(db);
  }

  Future<void> _insertDefaultAdmin(Database db) async {
    try {
      final result = await db.query(
        'admin',
        where: 'username = ?',
        whereArgs: ['Admin'],
        limit: 1,
      );
      if (result.isEmpty) {
        await db.insert('admin', {
          'username': 'Admin',
          'password': '00p1vm',
          'nama_admin': 'Administrator',
        });
        print('DatabaseHelper: Default admin created');
      }
    } catch (e) {
      print('DatabaseHelper: Error inserting default admin: $e');
    }
  }

  Future<void> _migrateDatabase(Database db, int oldVersion) async {
    print('DatabaseHelper: Migrating database from version $oldVersion');

    try {
      // Migrate aspirasi table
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

      // Create admin table for version upgrade
      if (oldVersion < 4) {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS admin(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            nama_admin TEXT DEFAULT 'Admin',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP
          )
        ''');
        print('DatabaseHelper: Admin table created during migration');

        // Insert default admin
        await _insertDefaultAdmin(db);
      }
    } catch (e) {
      print('DatabaseHelper: Migration error, recreating table: $e');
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
        CREATE TABLE aspirasi(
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
      print('DatabaseHelper: Error recreating table: $e');
    }
  }

  Future<int> insertAspirasi(Map<String, dynamic> data) async {
    try {
      final db = await database;
      return await db.insert('aspirasi', data);
    } catch (e) {
      print('DatabaseHelper: Error inserting aspirasi: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getAllAspirasi() async {
    try {
      final db = await database;
      return await db.query('aspirasi', orderBy: 'created_at DESC');
    } catch (e) {
      print('DatabaseHelper: Error getting aspirasi: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getAspirasiByNomorUnik(String nomorUnik) async {
    try {
      final db = await database;
      final results = await db.query(
        'aspirasi',
        where: 'UPPER(nomor_unik) = UPPER(?)',
        whereArgs: [nomorUnik],
        limit: 1,
      );
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      print('DatabaseHelper: Error getting aspirasi by nomor unik: $e');
      return null;
    }
  }

  Future<int> updateStatus(int id, String status) async {
    try {
      final db = await database;
      return await db.update(
        'aspirasi',
        {'status': status},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('DatabaseHelper: Error updating status: $e');
      return -1;
    }
  }

  Future<int> updateAspirasi(int id, Map<String, dynamic> data) async {
    try {
      final db = await database;
      return await db.update(
        'aspirasi',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('DatabaseHelper: Error updating aspirasi: $e');
      return -1;
    }
  }

  Future<int> deleteAspirasi(int id) async {
    try {
      final db = await database;
      return await db.delete('aspirasi', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('DatabaseHelper: Error deleting aspirasi: $e');
      return -1;
    }
  }

  Future<int> deleteAspirasiByNomorUnik(String nomorUnik) async {
    try {
      final db = await database;
      return await db.delete(
        'aspirasi',
        where: 'UPPER(nomor_unik) = UPPER(?)',
        whereArgs: [nomorUnik],
      );
    } catch (e) {
      print('DatabaseHelper: Error deleting aspirasi by nomor unik: $e');
      return -1;
    }
  }

  Future<int> updateFeedback(int id, String feedback) async {
    try {
      final db = await database;
      return await db.update(
        'aspirasi',
        {'feedback': feedback},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('DatabaseHelper: Error updating feedback: $e');
      return -1;
    }
  }

  // Admin methods
  Future<bool> validateAdminLogin(String username, String password) async {
    try {
      final db = await database;
      final results = await db.query(
        'admin',
        where: 'UPPER(username) = UPPER(?) AND password = ?',
        whereArgs: [username, password],
        limit: 1,
      );
      return results.isNotEmpty;
    } catch (e) {
      print('DatabaseHelper: Error validating admin login: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getAdminByUsername(String username) async {
    try {
      final db = await database;
      final results = await db.query(
        'admin',
        where: 'UPPER(username) = UPPER(?)',
        whereArgs: [username],
        limit: 1,
      );
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      print('DatabaseHelper: Error getting admin by username: $e');
      return null;
    }
  }

  Future<int> insertAdmin(Map<String, dynamic> data) async {
    try {
      final db = await database;
      return await db.insert('admin', data);
    } catch (e) {
      print('DatabaseHelper: Error inserting admin: $e');
      return -1;
    }
  }

  Future<int> updateAdmin(int id, Map<String, dynamic> data) async {
    try {
      final db = await database;
      return await db.update('admin', data, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('DatabaseHelper: Error updating admin: $e');
      return -1;
    }
  }
}
