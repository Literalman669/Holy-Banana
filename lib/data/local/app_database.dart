import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._(this._database);

  final Database _database;

  static const _databaseName = 'holy_banana.db';
  static const _databaseVersion = 1;

  static Future<AppDatabase> open() async {
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, _databaseName);
    final database = await openDatabase(
      fullPath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    return AppDatabase._(database);
  }

  Database get db => _database;

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        language TEXT NOT NULL,
        tags TEXT NOT NULL,
        coverImageUrl TEXT,
        lastUpdated INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE chapters (
        id TEXT PRIMARY KEY,
        bookId TEXT NOT NULL,
        title TEXT NOT NULL,
        position INTEGER NOT NULL,
        content TEXT NOT NULL,
        FOREIGN KEY(bookId) REFERENCES books(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE progress (
        bookId TEXT PRIMARY KEY,
        chapterId TEXT NOT NULL,
        percent REAL NOT NULL,
        lastReadAt INTEGER NOT NULL,
        FOREIGN KEY(bookId) REFERENCES books(id)
      );
    ''');

    await db.execute('''
      CREATE TABLE voice_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        voiceId TEXT NOT NULL,
        rate REAL NOT NULL,
        pitch REAL NOT NULL,
        volume REAL NOT NULL
      );
    ''');
  }
}
