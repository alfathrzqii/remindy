import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task_model.dart';

/// Persistence contract used by [TaskViewModel] so production uses SQLite
/// while tests can inject an in-memory repository without platform channels.
abstract interface class TaskRepository {
  Future<int> createTask(TaskModel task);
  Future<List<TaskModel>> readAllTasks();
  Future<int> updateTask(TaskModel task);
  Future<int> deleteTask(int id);
  Future<String?> readSetting(String key);
  Future<void> writeSetting(String key, String value);
}

class DatabaseHelper implements TaskRepository {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Future<Database>? _databaseFuture;

  DatabaseHelper._init();

  static const int _dbVersion = 2;
  static const String _dbFileName = 'remindy.db';

  /// Returns the singleton SQLite database, coalescing concurrent open calls.
  Future<Database> get database {
    return _databaseFuture ??= _initDB(_dbFileName);
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        category TEXT NOT NULL,
        priority INTEGER NOT NULL,
        is_reminder_active INTEGER NOT NULL,
        is_completed INTEGER NOT NULL
      )
    ''');
    await _createIndexesAndSettings(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createIndexesAndSettings(db);
    }
  }

  Future<void> _createIndexesAndSettings(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_deadline ON tasks(deadline)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_completed ON tasks(is_completed)',
    );
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<int> createTask(TaskModel task) async {
    final db = await database;
    return db.insert('tasks', task.toMap());
  }

  @override
  Future<List<TaskModel>> readAllTasks() async {
    final db = await database;
    final result = await db.query('tasks', orderBy: 'deadline ASC');
    return result.map(TaskModel.fromMap).toList(growable: false);
  }

  @override
  Future<int> updateTask(TaskModel task) async {
    final db = await database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[task.id],
    );
  }

  @override
  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<String?> readSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: const <String>['value'],
      where: 'key = ?',
      whereArgs: <Object?>[key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> writeSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      <String, Object?>{'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    final future = _databaseFuture;
    if (future != null) {
      final db = await future;
      await db.close();
      _databaseFuture = null;
    }
  }
}
