import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  
  static const _dbName = "health_mate.db";
  static const _dbVersion = 1;
  static const _tableName = "health_records";

  
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  DatabaseHelper._privateConstructor();

  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertRecord(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert(_tableName, row);
  }

  
  Future<List<Map<String, dynamic>>> getAllRecords() async {
    Database db = await instance.database;
    
    return await db.query(_tableName, orderBy: "date DESC");
  }

  
  Future<int> updateRecord(Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row['id'];
    return await db.update(
      _tableName,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  
  Future<int> deleteRecord(int id) async {
    Database db = await instance.database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  
  Future<Map<String, dynamic>?> getRecordByDate(String date) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> results = await db.query(
      _tableName,
      where: 'date = ?',
      whereArgs: [date],
    );
    
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }
}