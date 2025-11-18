import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/content.dart';
import '../models/review.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('revu.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        imagePath TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contentId INTEGER NOT NULL,
        rating REAL NOT NULL,
        comment TEXT NOT NULL,
        memorableQuote TEXT,
        watchedAt TEXT NOT NULL,
        FOREIGN KEY (contentId) REFERENCES contents (id) ON DELETE CASCADE
      )
    ''');
  }

  // Content 관련 메서드
  Future<int> insertContent(Content content) async {
    final db = await database;
    return await db.insert('contents', content.toMap());
  }

  Future<List<Content>> getAllContents() async {
    final db = await database;
    final result = await db.query('contents', orderBy: 'createdAt DESC');
    return result.map((map) => Content.fromMap(map)).toList();
  }

  Future<Content?> getContent(int id) async {
    final db = await database;
    final maps = await db.query(
      'contents',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Content.fromMap(maps.first);
    }
    return null;
  }

  Future<int> deleteContent(int id) async {
    final db = await database;
    return await db.delete(
      'contents',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Review 관련 메서드
  Future<int> insertReview(Review review) async {
    final db = await database;
    return await db.insert('reviews', review.toMap());
  }

  Future<Review?> getReviewByContentId(int contentId) async {
    final db = await database;
    final maps = await db.query(
      'reviews',
      where: 'contentId = ?',
      whereArgs: [contentId],
    );
    if (maps.isNotEmpty) {
      return Review.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Review>> getAllReviews() async {
    final db = await database;
    final result = await db.query('reviews', orderBy: 'watchedAt DESC');
    return result.map((map) => Review.fromMap(map)).toList();
  }

  Future<int> updateReview(Review review) async {
    final db = await database;
    return await db.update(
      'reviews',
      review.toMap(),
      where: 'id = ?',
      whereArgs: [review.id],
    );
  }

  Future<int> deleteReview(int id) async {
    final db = await database;
    return await db.delete(
      'reviews',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}