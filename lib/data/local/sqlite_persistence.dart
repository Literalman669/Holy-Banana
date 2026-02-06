import 'package:sqflite/sqflite.dart';

import '../../domain/models/models.dart';
import 'app_database.dart';
import 'local_persistence.dart';

class SqlitePersistence implements LocalPersistence {
  SqlitePersistence(this._database);

  final AppDatabase _database;

  @override
  Future<List<Book>> fetchBooks() async {
    final rows = await _database.db.query('books');
    return rows
        .map(
          (row) => Book(
            id: row['id'] as String,
            title: row['title'] as String,
            author: row['author'] as String,
            language: row['language'] as String,
            tags: (row['tags'] as String).split(',').where((tag) => tag.isNotEmpty).toList(),
            chapters: const [],
            coverImageUrl: row['coverImageUrl'] as String?,
            lastUpdated: DateTime.fromMillisecondsSinceEpoch(row['lastUpdated'] as int),
          ),
        )
        .toList();
  }

  @override
  Future<List<Chapter>> fetchChapters(String bookId) async {
    final rows = await _database.db.query(
      'chapters',
      where: 'bookId = ?',
      whereArgs: [bookId],
      orderBy: 'position ASC',
    );
    return rows
        .map(
          (row) => Chapter(
            id: row['id'] as String,
            bookId: row['bookId'] as String,
            title: row['title'] as String,
            position: row['position'] as int,
            content: row['content'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<Progress?> fetchProgress(String bookId) async {
    final rows = await _database.db.query(
      'progress',
      where: 'bookId = ?',
      whereArgs: [bookId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final row = rows.first;
    return Progress(
      bookId: row['bookId'] as String,
      chapterId: row['chapterId'] as String,
      percent: (row['percent'] as num).toDouble(),
      lastReadAt: DateTime.fromMillisecondsSinceEpoch(row['lastReadAt'] as int),
    );
  }

  @override
  Future<VoiceSettings?> fetchVoiceSettings() async {
    final rows = await _database.db.query('voice_settings', limit: 1);
    if (rows.isEmpty) {
      return null;
    }
    final row = rows.first;
    return VoiceSettings(
      voiceId: row['voiceId'] as String,
      rate: (row['rate'] as num).toDouble(),
      pitch: (row['pitch'] as num).toDouble(),
      volume: (row['volume'] as num).toDouble(),
    );
  }

  @override
  Future<void> saveBook(Book book) async {
    await _database.db.insert(
      'books',
      {
        'id': book.id,
        'title': book.title,
        'author': book.author,
        'language': book.language,
        'tags': book.tags.join(','),
        'coverImageUrl': book.coverImageUrl,
        'lastUpdated': book.lastUpdated.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> saveChapters(List<Chapter> chapters) async {
    final batch = _database.db.batch();
    for (final chapter in chapters) {
      batch.insert(
        'chapters',
        {
          'id': chapter.id,
          'bookId': chapter.bookId,
          'title': chapter.title,
          'position': chapter.position,
          'content': chapter.content,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> saveProgress(Progress progress) async {
    await _database.db.insert(
      'progress',
      {
        'bookId': progress.bookId,
        'chapterId': progress.chapterId,
        'percent': progress.percent,
        'lastReadAt': progress.lastReadAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> saveVoiceSettings(VoiceSettings settings) async {
    await _database.db.delete('voice_settings');
    await _database.db.insert('voice_settings', {
      'voiceId': settings.voiceId,
      'rate': settings.rate,
      'pitch': settings.pitch,
      'volume': settings.volume,
    });
  }
}
