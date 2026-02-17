import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

class AppDatabase {
  static AppDatabase? _instance;
  static Database? _database;

  AppDatabase._();

  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = p.join(documentsDirectory.path, AppConstants.databaseName);
    
    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        phone TEXT,
        password_hash TEXT NOT NULL,
        avatar_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    // Recycle points table
    await db.execute('''
      CREATE TABLE recycle_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        opening_time TEXT NOT NULL,
        closing_time TEXT NOT NULL,
        website_url TEXT,
        description TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    // Notes table
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        date INTEGER NOT NULL,
        alarm_time TEXT,
        alarm_enabled INTEGER DEFAULT 0,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Insert sample recycle points
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Sample recycle points in Udmurtia
    final samplePoints = [
      {
        'name': 'Пункт приёма вторсырья «ЭкоДом»',
        'type': 'Пластик',
        'address': 'г. Ижевск, ул. Пушкинская, 268',
        'latitude': 56.8519,
        'longitude': 53.2135,
        'opening_time': '09:00',
        'closing_time': '20:00',
        'website_url': 'https://ekodom18.ru',
        'description': 'Приём пластика, стекла, металла и бумаги. Экологичная переработка отходов.',
        'created_at': now,
      },
      {
        'name': 'Пункт приёма «Втор ресурс»',
        'type': 'Металл',
        'address': 'г. Ижевск, ул. Ключевой пос., 45',
        'latitude': 56.8420,
        'longitude': 53.2270,
        'opening_time': '08:00',
        'closing_time': '18:00',
        'website_url': null,
        'description': 'Приём чёрного и цветного металла.',
        'created_at': now,
      },
      {
        'name': 'Экологический пункт «Чистый город»',
        'type': 'Стекло',
        'address': 'г. Ижевск, ул. Ленина, 78',
        'latitude': 56.8580,
        'longitude': 53.2190,
        'opening_time': '10:00',
        'closing_time': '19:00',
        'website_url': 'https://cleancity.ru',
        'description': 'Приём стеклянной тары всех видов.',
        'created_at': now,
      },
      {
        'name': 'Пункт приёма макулатуры',
        'type': 'Бумага',
        'address': 'г. Глазов, ул. Короленко, 12',
        'latitude': 58.7289,
        'longitude': 52.4930,
        'opening_time': '09:00',
        'closing_time': '17:00',
        'website_url': null,
        'description': 'Приём картона, бумаги, журналов, книг.',
        'created_at': now,
      },
      {
        'name': 'Пункт «ЭкоТекстиль»',
        'type': 'Текстиль',
        'address': 'г. Воткинск, ул. Гагарина, 34',
        'latitude': 57.0500,
        'longitude': 53.9870,
        'opening_time': '08:00',
        'closing_time': '16:00',
        'website_url': 'https://ekotextil.ru',
        'description': 'Приём старой одежды и текстиля для переработки.',
        'created_at': now,
      },
      {
        'name': 'Пункт приёма электроники «ЭкоТех»',
        'type': 'Электроника',
        'address': 'г. Ижевск, ул. Удмуртская, 267',
        'latitude': 56.8520,
        'longitude': 53.2050,
        'opening_time': '10:00',
        'closing_time': '18:00',
        'website_url': 'https://ecotech-izhevsk.ru',
        'description': 'Приём старой электроники, батареек, ламп.',
        'created_at': now,
      },
    ];

    for (final point in samplePoints) {
      await db.insert('recycle_points', point);
    }
  }

  // User operations
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('users', user);
  }

  Future<int> updateUser(int id, Map<String, dynamic> user) async {
    final db = await database;
    return await db.update(
      'users',
      user,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Recycle points operations
  Future<List<Map<String, dynamic>>> getAllRecyclePoints() async {
    final db = await database;
    return await db.query('recycle_points', orderBy: 'name');
  }

  Future<Map<String, dynamic>?> getRecyclePointById(int id) async {
    final db = await database;
    final result = await db.query(
      'recycle_points',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> insertRecyclePoint(Map<String, dynamic> point) async {
    final db = await database;
    return await db.insert('recycle_points', point);
  }

  Future<int> updateRecyclePoint(int id, Map<String, dynamic> point) async {
    final db = await database;
    return await db.update(
      'recycle_points',
      point,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteRecyclePoint(int id) async {
    final db = await database;
    return await db.delete(
      'recycle_points',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Notes operations
  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await database;
    return await db.query('notes', orderBy: 'date DESC');
  }

  Future<List<Map<String, dynamic>>> getNotesByUserId(int userId) async {
    final db = await database;
    return await db.query(
      'notes',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
  }

  Future<Map<String, dynamic>?> getNoteById(int id) async {
    final db = await database;
    final result = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('notes', note);
  }

  Future<int> updateNote(int id, Map<String, dynamic> note) async {
    final db = await database;
    return await db.update(
      'notes',
      note,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}