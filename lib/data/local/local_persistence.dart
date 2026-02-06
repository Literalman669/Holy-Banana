import '../../domain/models/models.dart';

abstract class LocalPersistence {
  Future<void> saveBook(Book book);
  Future<void> saveChapters(List<Chapter> chapters);
  Future<void> saveProgress(Progress progress);
  Future<void> saveVoiceSettings(VoiceSettings settings);

  Future<List<Book>> fetchBooks();
  Future<List<Chapter>> fetchChapters(String bookId);
  Future<Progress?> fetchProgress(String bookId);
  Future<VoiceSettings?> fetchVoiceSettings();
}
