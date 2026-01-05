class NBackState {
  final int currentEvent;
  final int score;
  final int correct;
  final int wrong;
  final bool isGameOver;

  // Visual
  final int? currentPosition;
  final List<int> visualHistory;

  // Audio
  final String? currentLetter;
  final List<String> audioHistory;

  // Timer (seconds left)
  final int secondsLeft;

  const NBackState({
    required this.currentEvent,
    required this.score,
    required this.correct,
    required this.wrong,
    required this.isGameOver,
    required this.currentPosition,
    required this.currentLetter,
    required this.audioHistory,
    required this.visualHistory,
    required this.secondsLeft,
  });

  factory NBackState.initial({int? firstPos, String? firstLetter}) {
    return NBackState(
      currentEvent: 1,
      score: 0,
      correct: 0,
      wrong: 0,
      isGameOver: false,
      currentPosition: firstPos,
      currentLetter: firstLetter,
      audioHistory: firstLetter == null ? [] : [firstLetter],
      visualHistory: firstPos == null ? [] : [firstPos],
      secondsLeft: 60, // 1-minute game
    );
  }

  NBackState copyWith({
    int? currentEvent,
    int? score,
    int? correct,
    int? wrong,
    bool? isGameOver,
    int? currentPosition,
    String? currentLetter,
    List<String>? audioHistory,
    List<int>? visualHistory,
    int? secondsLeft,
  }) {
    return NBackState(
      currentEvent: currentEvent ?? this.currentEvent,
      score: score ?? this.score,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      isGameOver: isGameOver ?? this.isGameOver,
      currentPosition: currentPosition ?? this.currentPosition,
      currentLetter: currentLetter ?? this.currentLetter,
      audioHistory: audioHistory ?? this.audioHistory,
      visualHistory: visualHistory ?? this.visualHistory,
      secondsLeft: secondsLeft ?? this.secondsLeft,
    );
  }
}
