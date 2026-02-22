
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';
import '../models/train_trip.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('oncf_offline.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // La création des tables se fera dynamiquement
  }

  String _sanitizeTableName(String departure, String arrival) {
    final sanitizedDeparture = departure.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_').toUpperCase();
    final sanitizedArrival = arrival.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_').toUpperCase();
    return 'trains_${sanitizedDeparture}_TO_${sanitizedArrival}';
  }

  Future<void> createTable(String departure, String arrival) async {
    final db = await instance.database;
    final tableName = _sanitizeTableName(departure, arrival);
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        api_id INTEGER UNIQUE PRIMARY KEY,
        gare_depart TEXT NOT NULL,
        gare_arrivee TEXT NOT NULL,
        code_gare_depart TEXT NOT NULL,
        code_gare_arrivee TEXT NOT NULL,
        date_depart TEXT NOT NULL,
        date_arrivee TEXT NOT NULL,
        heure_depart TEXT NOT NULL,
        heure_arrivee TEXT NOT NULL,
        retard_minutes INTEGER NOT NULL,
        tracked INTEGER NOT NULL,
        date_depart_reel TEXT,
        date_arrivee_reel TEXT,
        json_blob TEXT NOT NULL,
        last_updated TEXT NOT NULL
      )
    ''');
  }

  Future<void> saveTrainTrips(String departure, String arrival, List<TrainTrip> trips) async {
    final db = await instance.database;
    final tableName = _sanitizeTableName(departure, arrival);
    await createTable(departure, arrival);
    final batch = db.batch();

    for (final trip in trips) {
      batch.insert(
        tableName,
        trip.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
  
  Future<List<String>> getSavedTables() async {
    final db = await instance.database;
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name LIKE 'trains_%_TO_%'");
    return tables.map((table) => table['name'] as String).toList();
  }

  Future<List<TrainTrip>> getTripsFromTable(String tableName) async {
    final db = await instance.database;
    final maps = await db.query(tableName);
    return maps.map((map) => TrainTrip.fromMap(map)).toList();
  }
}
