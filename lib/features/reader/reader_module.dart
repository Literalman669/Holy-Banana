import '../../data/local/local_persistence.dart';
import '../../domain/models/chapter.dart';
import '../../domain/models/progress.dart';

class ReaderModule {
  ReaderModule({required this.persistence});

  final LocalPersistence persistence;

  final String description =
      'Render chapters with themes, typography, and saved reading positions.';

  static ReaderModule bootstrap({required LocalPersistence persistence}) {
    return ReaderModule(persistence: persistence);
  }

  Future<List<Chapter>> loadChapters(String bookId) async {
    return persistence.fetchChapters(bookId);
  }

  Future<void> saveProgress(Progress progress) async {
    await persistence.saveProgress(progress);
  }
}
