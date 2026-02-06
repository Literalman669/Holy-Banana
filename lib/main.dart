import 'package:flutter/material.dart';

import 'data/local/app_database.dart';
import 'data/local/sqlite_persistence.dart';
import 'features/library/library_module.dart';
import 'features/library/library_screen.dart';
import 'features/offline_cache/offline_cache_module.dart';
import 'features/reader/reader_module.dart';
import 'features/sync/sync_module.dart';
import 'features/tts/tts_module.dart';

typedef AppModules = ({
  LibraryModule library,
  ReaderModule reader,
  TtsModule tts,
  SyncModule sync,
  OfflineCacheModule offlineCache,
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final modules = await initializeModules();
  runApp(HolyBananaApp(modules: modules));
}

Future<AppModules> initializeModules() async {
  final database = await AppDatabase.open();
  final persistence = SqlitePersistence(database);
  return (
    library: await LibraryModule.bootstrap(persistence: persistence),
    reader: ReaderModule.bootstrap(persistence: persistence),
    tts: TtsModule.bootstrap(persistence: persistence),
    sync: SyncModule.bootstrap(persistence: persistence),
    offlineCache: OfflineCacheModule.bootstrap(persistence: persistence),
  );
}

class HolyBananaApp extends StatelessWidget {
  const HolyBananaApp({super.key, required this.modules});

  final AppModules modules;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Holy Banana',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Holy Banana Reader'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ModuleTile(
              title: 'Library',
              description: modules.library.description,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LibraryScreen(module: modules.library),
                  ),
                );
              },
            ),
            _ModuleTile(
              title: 'Reader',
              description: modules.reader.description,
            ),
            _ModuleTile(
              title: 'Text-to-Speech',
              description: modules.tts.description,
            ),
            _ModuleTile(
              title: 'Sync',
              description: modules.sync.description,
            ),
            _ModuleTile(
              title: 'Offline Cache',
              description: modules.offlineCache.description,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.title,
    required this.description,
    this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(description),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
