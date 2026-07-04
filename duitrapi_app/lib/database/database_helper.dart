import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Hash password dengan SHA-256 sebelum disimpan.
  /// Ini memastikan password tidak pernah tersimpan dalam bentuk plaintext.
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('duitrapi.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Menentukan lokasi penyimpanan internal yang aman di HP Android
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Membuka database (akan otomatis membuat file jika belum ada)
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Syntax SQL untuk membuat Tabel Users dan Transaksi
  Future<void> _createDB(Database db, int version) async {
    // Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabel Transaksi
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        deskripsi TEXT NOT NULL,
        nominal REAL NOT NULL,
        kategori TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  // Upgrade database jika ada perubahan schema
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Jika upgrade dari version 1 ke 2, tambahkan tabel users
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          phone TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      // Tambahkan kolom user_id ke tabel transaksi jika belum ada
      try {
        await db.execute('ALTER TABLE transaksi ADD COLUMN user_id INTEGER DEFAULT 1');
      } catch (e) {
        // Kolom sudah ada
      }
    }
  }

  // ============ USER FUNCTIONS ============

  // 1. FUNGSI REGISTER (Menyimpan user baru)
  Future<int> registerUser(String name, String email, String password, String phone) async {
    final db = await instance.database;
    final now = DateTime.now().toIso8601String();
    
    try {
      return await db.insert('users', {
        'name': name,
        'email': email,
        'password': _hashPassword(password), // Hash sebelum disimpan
        'phone': phone,
        'created_at': now,
      });
    } catch (e) {
      // Email sudah terdaftar atau error lainnya
      throw Exception('Gagal mendaftar: ${e.toString()}');
    }
  }

  // 2. FUNGSI LOGIN (Validasi user)
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, _hashPassword(password)], // Bandingkan hash
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // 3. FUNGSI AMBIL USER BY ID
  Future<Map<String, dynamic>?> getUserById(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // 4. FUNGSI UPDATE PROFIL USER
  Future<int> updateUser(int userId, String name, String phone) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {
        'name': name,
        'phone': phone,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // 5. FUNGSI CEK EMAIL SUDAH TERDAFTAR
  Future<bool> emailExists(String email) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  // ============ TRANSACTION FUNCTIONS ============

  // 1. FUNGSI INSERT (Menyimpan transaksi baru hasil tebakan AI)
  Future<int> insertTransaksi(int userId, Map<String, dynamic> row) async {
    final db = await instance.database;
    row['user_id'] = userId;
    return await db.insert('transaksi', row);
  }

  // 2. FUNGSI SELECT ALL (Mengambil semua data untuk user tertentu)
  Future<List<Map<String, dynamic>>> queryAllTransaksi(int userId) async {
    final db = await instance.database;
    return await db.query(
      'transaksi',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // 3. FUNGSI AMBIL TOTAL PER KATEGORI (Untuk grafik Chart)
  Future<List<Map<String, dynamic>>> getTotalPerKategori(int userId) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT kategori, SUM(nominal) as total 
      FROM transaksi 
      WHERE user_id = ?
      GROUP BY kategori
    ''', [userId]);
  }

  // 4. FUNGSI DELETE (Menghapus transaksi)
  Future<int> deleteTransaksi(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transaksi',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Fungsi untuk menutup database jika aplikasi ditutup
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}