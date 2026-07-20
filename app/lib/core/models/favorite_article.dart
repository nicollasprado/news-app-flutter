import 'package:app/core/models/article.dart';

class FavoriteArticle {
  final String id;
  final String title;
  final String author;
  final String postedAt;
  final String imageUrl;
  final String summary;
  final String body;
  final String note;
  final int savedAt;

  const FavoriteArticle({
    required this.id,
    required this.title,
    required this.author,
    required this.postedAt,
    required this.imageUrl,
    required this.summary,
    required this.body,
    this.note = '',
    required this.savedAt,
  });

  static const String table = 'favorites';
  static const String colId = 'id';
  static const String colTitle = 'title';
  static const String colAuthor = 'author';
  static const String colPostedAt = 'posted_at';
  static const String colImageUrl = 'image_url';
  static const String colSummary = 'summary';
  static const String colBody = 'body';
  static const String colNote = 'note';
  static const String colSavedAt = 'saved_at';

  Map<String, Object?> toMap() => <String, Object?>{
    colId: id,
    colTitle: title,
    colAuthor: author,
    colPostedAt: postedAt,
    colImageUrl: imageUrl,
    colSummary: summary,
    colBody: body,
    colNote: note,
    colSavedAt: savedAt,
  };

  factory FavoriteArticle.fromMap(Map<String, Object?> map) => FavoriteArticle(
    id: map[colId] as String,
    title: map[colTitle] as String,
    author: map[colAuthor] as String,
    postedAt: map[colPostedAt] as String,
    imageUrl: map[colImageUrl] as String,
    summary: map[colSummary] as String,
    body: map[colBody] as String,
    note: (map[colNote] as String?) ?? '',
    savedAt: map[colSavedAt] as int,
  );

  factory FavoriteArticle.fromArticle(
    Article article, {
    String note = '',
    required int savedAt,
  }) => FavoriteArticle(
    id: article.id,
    title: article.title,
    author: article.author,
    postedAt: article.postedAt,
    imageUrl: article.imageUrl,
    summary: article.summary,
    body: article.body,
    note: note,
    savedAt: savedAt,
  );

  Article toArticle() => Article(
    id: id,
    title: title,
    author: author,
    postedAt: postedAt,
    imageUrl: imageUrl,
    summary: summary,
    body: body,
  );

  FavoriteArticle copyWith({String? note}) => FavoriteArticle(
    id: id,
    title: title,
    author: author,
    postedAt: postedAt,
    imageUrl: imageUrl,
    summary: summary,
    body: body,
    note: note ?? this.note,
    savedAt: savedAt,
  );
}
