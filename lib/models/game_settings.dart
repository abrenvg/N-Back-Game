enum StimulusMode { visual, audio, dual }

class GameSettings {
  final int nBack;
  final int gridSize;
  final int totalEvents;
  final StimulusMode mode;
  final Duration eventInterval;
  final int numLetters;

  const GameSettings({
    required this.nBack,
    required this.mode,
    this.gridSize = 3,
    this.totalEvents = 20,
    this.eventInterval = const Duration(seconds: 2),
    this.numLetters = 5,
  });

  GameSettings copyWith({
    int? nBack,
    int? gridSize,
    int? totalEvents,
    StimulusMode? mode,
    Duration? eventInterval,
    int? numLetters,
  }) {
    return GameSettings(
      nBack: nBack ?? this.nBack,
      gridSize: gridSize ?? this.gridSize,
      totalEvents: totalEvents ?? this.totalEvents,
      mode: mode ?? this.mode,
      eventInterval: eventInterval ?? this.eventInterval,
      numLetters: numLetters ?? this.numLetters,
    );
  }
}
