import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // In-memory fallback for web environment
  final List<Map<String, dynamic>> _webAlerts = [];
  final List<Map<String, dynamic>> _webMessages = [];
  int _webAlertIdCounter = 1;
  int _webMessageIdCounter = 1;

  DatabaseHelper._init();

  Future<Database?> get database async {
    if (kIsWeb) return null;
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
    if (kIsWeb) {
      final newRow = Map<String, dynamic>.from(row);
      newRow['id'] = _webAlertIdCounter++;
      _webAlerts.add(newRow);
      return newRow['id'] as int;
    }
    final db = await database;
    return await db!.insert('alerts', row);
  }

  Future<List<Map<String, dynamic>>> queryAllAlerts() async {
    if (kIsWeb) {
      return List<Map<String, dynamic>>.from(_webAlerts);
    }
    final db = await database;
    return await db!.query('alerts');
  }

  Future<int> updateAlert(Map<String, dynamic> row) async {
    if (kIsWeb) {
      int id = row['id'];
      int idx = _webAlerts.indexWhere((element) => element['id'] == id);
      if (idx != -1) {
        _webAlerts[idx] = Map<String, dynamic>.from(row);
        return 1;
      }
      return 0;
    }
    final db = await database;
    int id = row['id'];
    return await db!.update('alerts', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAlert(int id) async {
    if (kIsWeb) {
      _webAlerts.removeWhere((element) => element['id'] == id);
      return 1;
    }
    final db = await database;
    return await db!.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Messages Operations ---
  Future<int> insertMessage(String name, String message) async {
    if (kIsWeb) {
      final item = {
        'id': _webMessageIdCounter++,
        'name': name,
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
      };
      _webMessages.insert(0, item);
      return item['id'] as int;
    }
    final db = await database;
    return await db!.insert('messages', {
      'name': name,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> queryAllMessages() async {
    if (kIsWeb) {
      return List<Map<String, dynamic>>.from(_webMessages);
    }
    final db = await database;
    return await db!.query('messages', orderBy: 'timestamp DESC');
  }

  Future<int> deleteMessage(int id) async {
    if (kIsWeb) {
      _webMessages.removeWhere((element) => element['id'] == id);
      return 1;
    }
    final db = await database;
    return await db!.delete('messages', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllMessages() async {
    if (kIsWeb) {
      int count = _webMessages.length;
      _webMessages.clear();
      return count;
    }
    final db = await database;
    return await db!.delete('messages');
  }
}
