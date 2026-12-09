// lib/services/db_service.dart
// Penyimpanan lokal sqflite: data tetap ada setelah aplikasi ditutup.
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/petani.dart';
import '../models/transaksi_gabah.dart';

class DbService {
  DbService._();

  static final DbService instance = DbService._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'gilingku.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE petani(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            subak TEXT NOT NULL,
            telepon TEXT NOT NULL,
            catatan TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE transaksi(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kode TEXT NOT NULL,
            petani_id INTEGER NOT NULL,
            berat_gabah REAL NOT NULL,
            kadar_air REAL NOT NULL,
            metode TEXT NOT NULL,
            status TEXT NOT NULL,
            tanggal TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE pengaturan(
            kunci TEXT PRIMARY KEY,
            nilai TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS pengaturan(
              kunci TEXT PRIMARY KEY,
              nilai TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  // --- Pengaturan (mis. nama operator) ---
  Future<String?> pengaturan(String kunci) async {
    final db = await database;
    final rows = await db.query(
      'pengaturan',
      where: 'kunci = ?',
      whereArgs: [kunci],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['nilai'] as String?;
  }

  Future<void> simpanPengaturan(String kunci, String nilai) async {
    final db = await database;
    await db.insert('pengaturan', {
      'kunci': kunci,
      'nilai': nilai,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> hapusPengaturan(String kunci) async {
    final db = await database;
    await db.delete('pengaturan', where: 'kunci = ?', whereArgs: [kunci]);
  }

  // --- Petani ---
  Future<List<Petani>> daftarPetani() async {
    final db = await database;
    final rows = await db.query('petani', orderBy: 'nama COLLATE NOCASE');
    return rows.map(Petani.fromMap).toList();
  }

  Future<int> simpanPetani(Petani petani) async {
    final db = await database;
    if (petani.id == null) {
      return db.insert('petani', petani.toMap());
    }
    await db.update(
      'petani',
      petani.toMap(),
      where: 'id = ?',
      whereArgs: [petani.id],
    );
    return petani.id!;
  }

  Future<void> hapusPetani(int id) async {
    final db = await database;
    await db.delete('petani', where: 'id = ?', whereArgs: [id]);
  }

  // --- Transaksi gabah ---
  Future<List<TransaksiGabah>> daftarTransaksi() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT t.*, p.nama AS petani_nama, p.subak AS petani_subak
      FROM transaksi t
      LEFT JOIN petani p ON p.id = t.petani_id
      ORDER BY t.tanggal DESC, t.id DESC
    ''');
    return rows.map(TransaksiGabah.fromMap).toList();
  }

  Future<int> simpanTransaksi(TransaksiGabah t) async {
    final db = await database;
    if (t.id == null) {
      return db.insert('transaksi', t.toMap());
    }
    await db.update('transaksi', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
    return t.id!;
  }

  Future<void> hapusTransaksi(int id) async {
    final db = await database;
    await db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> kodeBerikutnya() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COALESCE(MAX(CAST(SUBSTR(kode, 4) AS INTEGER)), 0) AS maks FROM transaksi",
    );
    final maks = (result.first['maks'] as num?)?.toInt() ?? 0;
    return '#G-${(maks + 1).toString().padLeft(3, '0')}';
  }
}
