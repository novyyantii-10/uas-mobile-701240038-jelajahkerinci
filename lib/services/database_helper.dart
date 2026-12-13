import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/destinasi_model.dart';
import '../models/rencana_trip_model.dart';
import 'data_awal.dart';

/// DatabaseHelper = satu-satunya class yang "berbicara" langsung dengan SQLite.
/// Memakai pola SINGLETON: hanya ada satu objek koneksi database
/// di seluruh aplikasi (DatabaseHelper.instance).
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _namaDb = 'jelajah_kerinci.db';
  static const int _versiDb = 1;
  static const String tabelDestinasi = 'destinasi';
  static const String tabelRencana = 'rencana_trip';

  Database? _database;

  /// Membuka database sekali saja, lalu dipakai ulang (lazy initialization).
  Future<Database> get database async {
    _database ??= await _bukaDatabase();
    return _database!;
  }

  Future<Database> _bukaDatabase() async {
    final folderDb = await getDatabasesPath();
    final lokasiFile = p.join(folderDb, _namaDb);
    return openDatabase(lokasiFile, version: _versiDb, onCreate: _onCreate);
  }

  /// onCreate HANYA dijalankan saat file database belum ada (instal pertama).
  /// Jika data awal diubah, hapus/uninstall aplikasi dulu agar onCreate jalan lagi.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabelDestinasi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        kecamatan TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        estimasi_biaya INTEGER NOT NULL DEFAULT 0,
        jam_buka TEXT NOT NULL,
        fasilitas TEXT NOT NULL,
        image_asset TEXT NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        is_favorit INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tabelRencana (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        destinasi_id INTEGER,
        nama_destinasi TEXT NOT NULL,
        tanggal_rencana TEXT NOT NULL,
        jumlah_orang INTEGER NOT NULL,
        estimasi_budget INTEGER NOT NULL,
        catatan TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (destinasi_id) REFERENCES $tabelDestinasi (id) ON DELETE SET NULL
      )
    ''');

    // Seed data: batch = kumpulkan banyak perintah, kirim sekaligus (lebih cepat).
    final batch = db.batch();
    for (final destinasi in dataAwalDestinasi) {
      batch.insert(tabelDestinasi, destinasi.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ===================== DESTINASI =====================

  Future<List<DestinasiModel>> getAllDestinasi() async {
    final db = await database;
    final hasil = await db.query(tabelDestinasi, orderBy: 'rating DESC');
    return hasil.map(DestinasiModel.fromMap).toList();
  }

  Future<int> updateFavorit(int id, bool isFavorit) async {
    final db = await database;
    return db.update(
      tabelDestinasi,
      {'is_favorit': isFavorit ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id], // tanda ? diisi dari whereArgs (aman dari SQL injection)
    );
  }

  // ================ RENCANA TRIP (CRUD) ================

  /// CREATE – mengembalikan id baris baru.
  Future<int> insertRencana(RencanaTripModel rencana) async {
    final db = await database;
    return db.insert(tabelRencana, rencana.toMap());
  }

  /// READ – semua rencana, diurutkan dari tanggal terdekat.
  Future<List<RencanaTripModel>> getAllRencana() async {
    final db = await database;
    final hasil = await db.query(tabelRencana, orderBy: 'tanggal_rencana ASC');
    return hasil.map(RencanaTripModel.fromMap).toList();
  }

  /// UPDATE – mengembalikan jumlah baris yang berubah.
  Future<int> updateRencana(RencanaTripModel rencana) async {
    final db = await database;
    return db.update(
      tabelRencana,
      rencana.toMap(),
      where: 'id = ?',
      whereArgs: [rencana.id],
    );
  }

  /// DELETE – mengembalikan jumlah baris yang terhapus.
  Future<int> deleteRencana(int id) async {
    final db = await database;
    return db.delete(tabelRencana, where: 'id = ?', whereArgs: [id]);
  }
}
