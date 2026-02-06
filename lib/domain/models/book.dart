import 'chapter.dart';

class Book {
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.language,
    required this.tags,
    required this.chapters,
    required this.coverImageUrl,
    required this.lastUpdated,
  });

  final String id;
  final String title;
  final String author;
  final String language;
  final List<String> tags;
  final List<Chapter> chapters;
  final String? coverImageUrl;
  final DateTime lastUpdated;

  Book copyWith({
    String? title,
    String? author,
    String? language,
    List<String>? tags,
    List<Chapter>? chapters,
    String? coverImageUrl,
    DateTime? lastUpdated,
  }) {
    return Book(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      language: language ?? this.language,
      tags: tags ?? this.tags,
      chapters: chapters ?? this.chapters,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
