import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finapp.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // Table for storing alerts / alarms
    await db.execute('''
      CREATE TABLE alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        symbol TEXT NOT NULL,
        is_mutual_fund INTEGER NOT NULL,
        target_price REAL NOT NULL,
        is_above INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Table for storing alert notification log / message history
    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
  }

  // --- Alerts Operations ---
  Future<int> insertAlert(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('alerts', row);
  }

  Future<List<Map<String, dynamic>>> queryAllAlerts() async {
    final db = await instance.database;
    return await db.query('alerts');
  }

  Future<int> updateAlert(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('alerts', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAlert(int id) async {
    final db = await instance.database;
    return await db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Messages Operations ---
  Future<int> insertMessage(String name, String message) async {
    final db = await instance.database;
    return await db.insert('messages', {
      'name': name,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> queryAllMessages() async {
    final db = await instance.database;
    return await db.query('messages', orderBy: 'timestamp DESC');
  }

  Future<int> deleteMessage(int id) async {
    final db = await instance.database;
    return await db.delete('messages', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllMessages() async {
    final db = await instance.database;
    return await db.delete('messages');
  }
}
