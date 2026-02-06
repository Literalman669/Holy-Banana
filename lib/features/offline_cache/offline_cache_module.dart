import '../../data/local/local_persistence.dart';
import '../../domain/models/chapter.dart';

class OfflineCacheModule {
  OfflineCacheModule({required this.persistence});

  final LocalPersistence persistence;

  final String description =
      'Cache chapters and assets locally for offline reading.';

  static OfflineCacheModule bootstrap({required LocalPersistence persistence}) {
    return OfflineCacheModule(persistence: persistence);
  }

  Future<void> cacheChapters(List<Chapter> chapters) async {
    await persistence.saveChapters(chapters);
  }
}
