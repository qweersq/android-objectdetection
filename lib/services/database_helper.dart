import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade, // Tambahkan ini
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        email TEXT,
        name TEXT,
        branch_id INTEGER,
        token STRING,
        sensor_id INTEGER,
        device_token TEXT,
        isAlarmActive INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
    CREATE TABLE pending_alerts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sensor_id INTEGER,
      payload TEXT,
      created_at TEXT
    )
  ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<void> insertUser(Map<String, dynamic> user) async {
    final dbClient = await db;
    await dbClient.insert(
      'user',
      user,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getUser() async {
    final dbClient = await db;
    final result = await dbClient.query('user', limit: 1);
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> updateUserField(String key, dynamic value) async {
    final dbClient = await db;
    await dbClient.update(
      'user',
      {key: value},
      where: 'id = (SELECT id FROM user LIMIT 1)', // asumsi hanya 1 user
    );
  }

  Future<void> insertPendingAlert(Map<String, dynamic> data) async {
    final dbClient = await db;
    await dbClient.insert('pending_alerts', data);
  }

  Future<List<Map<String, dynamic>>> getPendingAlerts() async {
    final dbClient = await db;
    return await dbClient.query('pending_alerts');
  }

  Future<Map<String, dynamic>?> getNextPendingAlert() async {
    final dbClient = await db;
    final res = await dbClient.query(
      'pending_alerts',
      orderBy: 'id ASC',
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> deletePendingAlertBySensor(int sensorId) async {
    final dbClient = await db;
    await dbClient.delete(
      'pending_alerts',
      where: 'sensor_id = ?',
      whereArgs: [sensorId],
    );
  }

  Future<void> deleteUser() async {
    final dbClient = await db;
    await dbClient.delete('user');
  }

  Future<void> deleteAllPendingAlerts() async {
    final dbClient = await db;
    await dbClient.delete('pending_alerts');
  }

  Future<void> deleteDatabaseFile() async {
    final path = join(await getDatabasesPath(), 'app.db');
    await deleteDatabase(path);
    print('🧹 Database file dihapus.');
  }

  Future<void> updateDeviceToken(String token) async {
    final dbClient = await db;
    await dbClient.update('user', {
      'device_token': token,
    }, where: 'id = (SELECT id FROM user LIMIT 1)');
  }
}
