import '../../data/local/local_persistence.dart';
import '../../domain/models/voice_settings.dart';

class TtsModule {
  TtsModule({required this.persistence});

  final LocalPersistence persistence;

  final String description =
      'Configure voices, playback speed, and manage narrated sessions.';

  static TtsModule bootstrap({required LocalPersistence persistence}) {
    return TtsModule(persistence: persistence);
  }

  Future<void> updateVoiceSettings(VoiceSettings settings) async {
    await persistence.saveVoiceSettings(settings);
  }

  Future<VoiceSettings?> loadVoiceSettings() async {
    return persistence.fetchVoiceSettings();
  }
}
