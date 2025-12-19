import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // user table
        await db.execute('''
          CREATE TABLE user(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            image TEXT
          )
        ''');

        // tasks table
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            isDone INTEGER
          )
        ''');
      },
    );
  }

  // ===================== USER =====================
  Future<void> saveUser(String name, String image) async {
    final db = await database;
    final existing = await getUser();
    if (existing == null) {
      await db.insert('user', {'name': name, 'image': image});
    } else {
      await db.update('user', {'name': name, 'image': image},
          where: 'id = ?', whereArgs: [existing['id']]);
    }
  }

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final res = await db.query('user');
    return res.isNotEmpty ? res.first : null;
  }

  // ===================== TASKS =====================
  Future<void> insertTask(String title) async {
    final db = await database;
    await db.insert('tasks', {'title': title, 'isDone': 0});
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await database;
    return db.query('tasks');
  }

  Future<List<Map<String, dynamic>>> getDoneTasks() async {
    final db = await database;
    return db.query('tasks', where: 'isDone = 1');
  }

  Future<void> updateTask(int id, String title) async {
    final db = await database;
    await db.update('tasks', {'title': title}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleDone(int id, int value) async {
    final db = await database;
    await db.update('tasks', {'isDone': value}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
