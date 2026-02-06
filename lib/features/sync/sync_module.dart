import '../../data/local/local_persistence.dart';
import '../../domain/models/progress.dart';

class SyncModule {
  SyncModule({required this.persistence});

  final LocalPersistence persistence;

  final String description =
      'Sync reading progress and settings across iOS and Windows devices.';

  static SyncModule bootstrap({required LocalPersistence persistence}) {
    return SyncModule(persistence: persistence);
  }

  Future<Progress?> latestProgress(String bookId) async {
    return persistence.fetchProgress(bookId);
  }
}
