import 'dart:io';

import 'package:path_provider/path_provider.dart'; // untuk lokasi penyimpanan file db
import 'package:running_tracker/model/lari_model.dart'; // model utama lari
import 'package:running_tracker/model/lari_detail_model.dart'; // model detail lari
import 'package:sqflite/sqflite.dart'; // library database SQLite
import 'package:path/path.dart'; // util join path
import 'package:syncfusion_flutter_maps/maps.dart'; // untuk MapLatLng

class DatabaseInstance {
  final String _databaseName = 'running_tracker.db'; // nama file db
  final int _databaseVersion = 2; // versi db (kalau naik → migrate ulang)

  // Nama & kolom tabel lari
  final String lariTableName = 'lari';
  final String idLari = 'id';
  final String mulai = 'mulai';
  final String selesai = 'selesai';

  // Nama & kolom tabel detail lari
  final String lariDetailTableName = 'lari_detail';
  final String idLariDetail = 'id';
  final String lariId = 'lari_id';
  final String waktu = 'waktu';
  final String latitude = 'latitude';
  final String longitude = 'longitude';

  Database? _database; // instance database (lazy init)

  // Getter database (singleton), buka db hanya sekali
  Future<Database> database() async {
    if (_database != null) return _database!;
    _database = await _initDatabse();
    return _database!;
  }

  // Inisialisasi database → buat file di document directory
  Future<Database> _initDatabse() async {
    Directory documentDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate, // kalau db belum ada → buat tabel
    );
  }

  // Buat tabel baru saat database pertama kali dibuat
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${lariTableName}(
      $idLari INTEGER PRIMARY KEY,
      $mulai TEXT,
      $selesai TEXT)''');

    await db.execute('''
      CREATE TABLE ${lariDetailTableName}(
      $idLariDetail INTEGER PRIMARY KEY AUTOINCREMENT,
      $lariId INTEGER,
      $waktu TEXT,
      $latitude REAL,
      $longitude REAL)''');
  }

  // Ambil semua data lari (urut id DESC)
  Future<List<LariModel>> getAllLari() async {
    final db = await database();
    final data = await db.query(lariTableName, orderBy: "$idLari DESC");
    return data.map((e) => LariModel.fromJson(e)).toList();
  }

  // Ambil detail lari (rute koordinat) berdasarkan lariId
  Future<List<MapLatLng>> getDetailLari(int lariIdParam) async {
    final db = await database();
    final data = await db.query(
      lariDetailTableName,
      where: "$lariId = ?",
      whereArgs: [lariIdParam],
    );

    final result = data.map((e) => LariDetailModel.fromJson(e)).toList();
    return result.map((e) => MapLatLng(e.latitude, e.longitude)).toList();
  }

  // Insert data baru ke tabel lari
  Future<int> insertLari(Map<String, dynamic> row) async {
    final db = await database();
    return await db.insert(lariTableName, row);
  }

  // Insert data detail lari (titik koordinat) ke tabel lari_detail
  Future<int> insertDetailLari(Map<String, dynamic> row) async {
    final db = await database();
    return await db.insert(lariDetailTableName, row);
  }

  // Update data lari berdasarkan id
  Future<int> updateLari(int lariIdParam, Map<String, dynamic> row) async {
    final db = await database();
    return await db.update(
      lariTableName,
      row,
      where: '$idLari = ?',
      whereArgs: [lariIdParam],
    );
  }
}
