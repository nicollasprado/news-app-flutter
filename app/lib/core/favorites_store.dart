import 'package:app/core/data/favorites_database.dart';
import 'package:app/core/models/article.dart';
import 'package:app/core/models/favorite_article.dart';
import 'package:flutter/foundation.dart';

class FavoritesStore extends ChangeNotifier {
  final FavoritesDatabase _db = FavoritesDatabase.instance;

  final Map<String, FavoriteArticle> _items = <String, FavoriteArticle>{};

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> init() async {
    final List<FavoriteArticle> stored = await _db.getAll();
    _items
      ..clear()
      ..addEntries(stored.map((f) => MapEntry(f.id, f)));
    _loaded = true;
    debugPrint('[FavoritesStore] init -> ${_items.length} favorito(s)');
    notifyListeners();
  }

  bool isFavorite(String id) => _items.containsKey(id);

  int get count => _items.length;

  List<FavoriteArticle> get items => _items.values.toList();

  FavoriteArticle? favoriteById(String id) => _items[id];

  Future<bool> toggle(Article article) async {
    if (_items.containsKey(article.id)) {
      await remove(article.id);
      return false;
    }
    final favorite = FavoriteArticle.fromArticle(
      article,
      savedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _db.insert(favorite);
    final reordered = <String, FavoriteArticle>{article.id: favorite}
      ..addAll(_items);
    _items
      ..clear()
      ..addAll(reordered);
    debugPrint(
      '[FavoritesStore] insert id=${article.id} (total=${_items.length})',
    );
    notifyListeners();
    return true;
  }

  Future<void> remove(String id) async {
    await _db.delete(id);
    _items.remove(id);
    debugPrint('[FavoritesStore] delete id=$id (total=${_items.length})');
    notifyListeners();
  }

  Future<void> updateNote(String id, String note) async {
    final current = _items[id];
    if (current == null) return;
    await _db.updateNote(id, note);
    _items[id] = current.copyWith(note: note);
    debugPrint('[FavoritesStore] updateNote id=$id');
    notifyListeners();
  }
}

final FavoritesStore favoritesStore = FavoritesStore();
