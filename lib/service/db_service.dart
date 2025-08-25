import 'package:ai_translate_app/model/translation_modeld.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'translations.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE translations(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fromLang TEXT,
            toLang TEXT,
            inputText TEXT,
            translatedText TEXT,
            isLiked INTEGER,
            createdAt INTEGER
          )
        ''');
      },
    );
  }

  static Future<int> insert(TranslationModel model) async {
    final db = await database;
    return db.insert('translations', model.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<TranslationModel>> getAll() async {
    final db = await database;
    final maps = await db.query('translations', orderBy: 'createdAt DESC');
    return maps.map((e) => TranslationModel.fromMap(e)).toList();
  }

  static Future<List<TranslationModel>> getLiked() async {
    final db = await database;
    final maps = await db.query('translations',
        where: 'isLiked = ?', whereArgs: [1], orderBy: 'createdAt DESC');
    return maps.map((e) => TranslationModel.fromMap(e)).toList();
  }

  static Future<void> setLike(int id, bool isLiked) async {
    final db = await database;
    await db.update('translations', {'isLiked': isLiked ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteAll() async {
    final db = await database;
    await db.delete('translations');
  }
}