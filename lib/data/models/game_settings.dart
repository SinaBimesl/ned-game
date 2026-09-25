class GameSettings {
  const GameSettings({
    this.musicEnabled = true,
    this.soundEnabled = true,
    this.languageCode = 'en',
  });

  final bool musicEnabled;
  final bool soundEnabled;
  final String languageCode;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? soundEnabled,
    String? languageCode,
  }) {
    return GameSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
