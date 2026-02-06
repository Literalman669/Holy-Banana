class VoiceSettings {
  VoiceSettings({
    required this.voiceId,
    required this.rate,
    required this.pitch,
    required this.volume,
  });

  final String voiceId;
  final double rate;
  final double pitch;
  final double volume;
}
