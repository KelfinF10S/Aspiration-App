import 'package:sqlite3/sqlite3.dart';
import 'dart:io';
import 'models/aspirasi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<void> connect() async {
    final dbPath = 'database.db';
    _database = sqlite3.open(dbPath);

    _database!.execute('''
      CREATE TABLE IF NOT EXISTS admin (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    _database!.execute('''
      CREATE TABLE IF NOT EXISTS aspirasi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_unik TEXT NOT NULL,
        nama_siswa TEXT NOT NULL,
        nis TEXT NOT NULL,
        keluhan TEXT NOT NULL,
        isi_aspirasi TEXT NOT NULL,
        kategori TEXT DEFAULT 'Lainnya',
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        status TEXT DEFAULT 'pending',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    final result = _database!.select(
        'SELECT COUNT(*) as count FROM admin WHERE username = ?', ['Admin']);
    if (result.first['count'] == 0) {
      _database!.execute('INSERT INTO admin (username, password) VALUES (?, ?)',
          ['Admin', '00p1vm']);
      print('Default admin created: Admin / 00p1vm');
    }
  }

  Database get connection {
    if (_database == null) {
      throw Exception('Database not connected. Call connect() first.');
    }
    return _database!;
  }

  void close() {
    _database?.dispose();
  }

  Future<bool> saveAspirasi(Aspirasi aspirasi) async {
    try {
      final conn = connection;

      conn.execute(
        '''
        INSERT INTO aspirasi
        (nomor_unik, nama_siswa, nis, keluhan, isi_aspirasi, kategori, tanggal, waktu, status)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          aspirasi.nomorUnik,
          aspirasi.namaSiswa,
          aspirasi.nis,
          aspirasi.keluhan,
          aspirasi.isiAspirasi,
          aspirasi.kategori,
          '${aspirasi.tanggal.year}-${aspirasi.tanggal.month.toString().padLeft(2, '0')}-${aspirasi.tanggal.day.toString().padLeft(2, '0')}',
          aspirasi.waktu,
          aspirasi.status,
        ],
      );

      return true;
    } catch (e) {
      print('Error saving aspirasi: $e');
      return false;
    }
  }

  Future<List<Aspirasi>> loadAllAspirasi() async {
    try {
      final conn = connection;

      final results = conn.select(
        'SELECT * FROM aspirasi ORDER BY created_at DESC',
      );

      final aspirasiList = results.map((row) {
        final dateString = row['tanggal'] as String? ?? '';
        final dateParts = dateString.split('-');
        DateTime date = DateTime.now();
        if (dateParts.length == 3) {
          try {
            date = DateTime(int.parse(dateParts[0]), int.parse(dateParts[1]),
                int.parse(dateParts[2]));
          } catch (e) {
            date = DateTime.now();
          }
        }

        return Aspirasi(
          nomorUnik: row['nomor_unik'] as String? ?? '',
          namaSiswa: row['nama_siswa'] as String? ?? '',
          nis: row['nis'] as String? ?? '',
          keluhan: row['keluhan'] as String? ?? '',
          isiAspirasi: row['isi_aspirasi'] as String? ?? '',
          kategori: row['kategori'] as String? ?? 'Lainnya',
          tanggal: date,
          waktu: row['waktu'] as String? ?? '',
          status: row['status'] as String? ?? 'pending',
        );
      }).toList();

      return aspirasiList;
    } catch (e) {
      print('Error loading aspirasi: $e');
      return [];
    }
  }

  Future<bool> updateStatus(int id, String status) async {
    try {
      final conn = connection;
      conn.execute(
        'UPDATE aspirasi SET status = ? WHERE id = ?',
        [status, id],
      );
      return true;
    } catch (e) {
      print('Error updating status: $e');
      return false;
    }
  }

  Future<bool> deleteAspirasi(int id) async {
    try {
      final conn = connection;
      conn.execute(
        'DELETE FROM aspirasi WHERE id = ?',
        [id],
      );
      return true;
    } catch (e) {
      print('Error deleting aspirasi: $e');
      return false;
    }
  }

  Future<bool> validateAdminLogin(String username, String password) async {
    try {
      final db = connection;

      final results = db.select(
        'SELECT username, password FROM admin WHERE username = ?',
        [username],
      );

      if (results.isEmpty) {
        return false;
      }

      final dbUsername = results.first['username'];
      final dbPassword = results.first['password'];

      return password == dbPassword;
    } catch (e) {
      print('Error validating admin login: $e');
      return false;
    }
  }
}
