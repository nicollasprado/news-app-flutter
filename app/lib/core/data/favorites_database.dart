import 'package:app/core/models/favorite_article.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class FavoritesDatabase {
  FavoritesDatabase._();
  static final FavoritesDatabase instance = FavoritesDatabase._();

  static const String _dbName = 'mynews.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final String path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${FavoriteArticle.table} (
        ${FavoriteArticle.colId}       TEXT PRIMARY KEY,
        ${FavoriteArticle.colTitle}    TEXT NOT NULL,
        ${FavoriteArticle.colAuthor}   TEXT NOT NULL,
        ${FavoriteArticle.colPostedAt} TEXT NOT NULL,
        ${FavoriteArticle.colImageUrl} TEXT NOT NULL,
        ${FavoriteArticle.colSummary}  TEXT NOT NULL,
        ${FavoriteArticle.colBody}     TEXT NOT NULL,
        ${FavoriteArticle.colNote}     TEXT NOT NULL DEFAULT '',
        ${FavoriteArticle.colSavedAt}  INTEGER NOT NULL
      )
    ''');
  }

  Future<void> insert(FavoriteArticle favorite) async {
    final db = await database;
    await db.insert(
      FavoriteArticle.table,
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FavoriteArticle>> getAll() async {
    final db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      FavoriteArticle.table,
      orderBy: '${FavoriteArticle.colSavedAt} DESC',
    );
    return rows.map(FavoriteArticle.fromMap).toList();
  }

  Future<void> updateNote(String id, String note) async {
    final db = await database;
    await db.update(
      FavoriteArticle.table,
      {FavoriteArticle.colNote: note},
      where: '${FavoriteArticle.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(String id) async {
    final db = await database;
    await db.delete(
      FavoriteArticle.table,
      where: '${FavoriteArticle.colId} = ?',
      whereArgs: [id],
    );
  }
}
