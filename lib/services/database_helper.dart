import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'bgi_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pegawai (
        id_personal TEXT PRIMARY KEY,
        nama TEXT,
        jabatan TEXT,
        unit_kerja TEXT,
        password TEXT,
        tanggal_lahir TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE absensi (
        id_personal TEXT,
        tanggal TEXT,
        cekin TEXT,
        cekout TEXT,
        PRIMARY KEY (id_personal, tanggal)
      )
    ''');
  }

  // Pegawai operations
  Future<int> insertPegawai(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('pegawai', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getPegawai(String idPersonal) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'pegawai',
      where: 'id_personal = ?',
      whereArgs: [idPersonal],
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // Absensi operations
  Future<int> insertAbsensi(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('absensi', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getAbsensi(String idPersonal, String tanggal) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'absensi',
      where: 'id_personal = ? AND tanggal = ?',
      whereArgs: [idPersonal, tanggal],
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updateAbsensi(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.update(
      'absensi',
      row,
      where: 'id_personal = ? AND tanggal = ?',
      whereArgs: [row['id_personal'], row['tanggal']],
    );
  }

  // Debug operation to see all data
  Future<void> debugPrintDatabase() async {
    Database db = await database;
    
    print('--- TABLE: pegawai ---');
    List<Map<String, dynamic>> pegawai = await db.query('pegawai');
    for (var row in pegawai) {
      print(row);
    }

    print('\n--- TABLE: absensi ---');
    List<Map<String, dynamic>> absensi = await db.query('absensi');
    for (var row in absensi) {
      print(row);
    }
    print('----------------------');
  }
}
