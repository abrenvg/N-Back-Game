// import 'dart:async';
// import 'dart:math';
//
// import 'package:flutter/foundation.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../models/game_settings.dart';
// import '../models/nback_state.dart';
// import '../services/audio_service.dart';
//
// class NBackViewModel extends ChangeNotifier {
//   static const _highScoreKey = 'high_score';
//   static const _prefNBack = 'pref_nback';
//   static const _prefTotalEvents = 'pref_total_events';
//   static const _prefEventIntervalMs = 'pref_event_interval_ms';
//   static const _prefGridSize = 'pref_grid_size';
//   static const _prefNumLetters = 'pref_num_letters';
//
//   late GameSettings _settings;
//   NBackState? _state;
//
//   final Random _random = Random();
//   final AudioService _audio = AudioService();
//
//   Timer? _eventTimer;
//   Timer? _countdownTimer;
//
//   int _highScore = 0;
//   int get highScore => _highScore;
//
//   GameSettings get settings => _settings;
//   NBackState? get state => _state;
//
//   bool get isGameRunning => _state != null && !_state!.isGameOver;
//
//   NBackViewModel() {
//     _settings = const GameSettings(
//       nBack: 1,
//       mode: StimulusMode.visual,
//       gridSize: 3,
//       totalEvents: 20,
//       eventInterval: Duration(seconds: 2),
//       numLetters: 5,
//     );
//     _loadHighScore();
//     _loadSettings();
//   }
//
//   // HIGH SCORE
//   Future<void> _loadHighScore() async {
//     final prefs = await SharedPreferences.getInstance();
//     _highScore = prefs.getInt(_highScoreKey) ?? 0;
//     notifyListeners();
//   }
//
//   Future<void> _updateHighScoreIfNeeded() async {
//     if (_state == null) return;
//     if (_state!.score <= _highScore) return;
//
//     _highScore = _state!.score;
//     notifyListeners();
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt(_highScoreKey, _highScore);
//   }
//
//   // SETTINGS PERSISTENCE
//   Future<void> _loadSettings() async {
//     final prefs = await SharedPreferences.getInstance();
//
//     final nBack = prefs.getInt(_prefNBack);
//     final totalEvents = prefs.getInt(_prefTotalEvents);
//     final intervalMs = prefs.getInt(_prefEventIntervalMs);
//     final gridSize = prefs.getInt(_prefGridSize);
//     final numLetters = prefs.getInt(_prefNumLetters);
//
//     _settings = _settings.copyWith(
//       nBack: nBack ?? _settings.nBack,
//       totalEvents: totalEvents ?? _settings.totalEvents,
//       eventInterval: intervalMs != null
//           ? Duration(milliseconds: intervalMs)
//           : _settings.eventInterval,
//       gridSize: gridSize ?? _settings.gridSize,
//       numLetters: numLetters ?? _settings.numLetters,
//     );
//     notifyListeners();
//   }
//
//   Future<void> saveSettings() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt(_prefNBack, _settings.nBack);
//     await prefs.setInt(_prefTotalEvents, _settings.totalEvents);
//     await prefs.setInt(
//         _prefEventIntervalMs, _settings.eventInterval.inMilliseconds);
//     await prefs.setInt(_prefGridSize, _settings.gridSize);
//     await prefs.setInt(_prefNumLetters, _settings.numLetters);
//   }
//
//   // SETTINGS UPDATES
//   void updateMode(StimulusMode mode) {
//     _settings = _settings.copyWith(mode: mode);
//     notifyListeners();
//   }
//
//   void updateN(int n) {
//     _settings = _settings.copyWith(nBack: n);
//     notifyListeners();
//   }
//
//   void updateEventInterval(double seconds) {
//     _settings =
//         _settings.copyWith(eventInterval: Duration(milliseconds: (seconds * 1000).round()));
//     notifyListeners();
//   }
//
//   void updateTotalEvents(int num) {
//     _settings = _settings.copyWith(totalEvents: num);
//     notifyListeners();
//   }
//
//   void updateGridSize(int size) {
//     _settings = _settings.copyWith(gridSize: size);
//     notifyListeners();
//   }
//
//   void updateNumLetters(int count) {
//     _settings = _settings.copyWith(numLetters: count);
//     notifyListeners();
//   }
//
//   // GAME START
//   void startGame() {
//     _eventTimer?.cancel();
//     _countdownTimer?.cancel();
//
//     final bool useVisual =
//         _settings.mode == StimulusMode.visual || _settings.mode == StimulusMode.dual;
//     final bool useAudio =
//         _settings.mode == StimulusMode.audio || _settings.mode == StimulusMode.dual;
//
//     final int? firstPos = useVisual ? _randomPos() : null;
//     final String? firstLetter =
//     useAudio ? _audio.randomLetter(_settings.numLetters) : null;
//
//     _state = NBackState.initial(firstPos: firstPos, firstLetter: firstLetter);
//
//     if (useAudio && firstLetter != null) {
//       _audio.speak(firstLetter);
//     }
//
//     _startCountdown();
//     _startEventLoop();
//     notifyListeners();
//   }
//
//   // EVENTS LOOP
//   void _startEventLoop() {
//     _eventTimer?.cancel();
//     _eventTimer =
//         Timer.periodic(_settings.eventInterval, (_) => _nextStimulus());
//   }
//
//   void _nextStimulus() {
//     if (_state == null || _state!.isGameOver) return;
//     final s = _state!;
//     final nextEvent = s.currentEvent + 1;
//
//     if (nextEvent > _settings.totalEvents) {
//       endGame();
//       return;
//     }
//
//     final bool useVisual =
//         _settings.mode == StimulusMode.visual || _settings.mode == StimulusMode.dual;
//     final bool useAudio =
//         _settings.mode == StimulusMode.audio || _settings.mode == StimulusMode.dual;
//
//     int? nextPos = s.currentPosition;
//     String? nextLetter = s.currentLetter;
//     List<int> visualHistory = List<int>.from(s.visualHistory);
//     List<String> audioHistory = List<String>.from(s.audioHistory);
//
//     if (useVisual) {
//       nextPos = _randomPos();
//       visualHistory.add(nextPos);
//     }
//
//     if (useAudio) {
//       nextLetter = _audio.randomLetter(_settings.numLetters);
//       audioHistory.add(nextLetter);
//       _audio.speak(nextLetter);
//     }
//
//     _state = s.copyWith(
//       currentEvent: nextEvent,
//       currentPosition: nextPos,
//       currentLetter: nextLetter,
//       visualHistory: visualHistory,
//       audioHistory: audioHistory,
//     );
//
//     notifyListeners();
//   }
//
//   //  COUNTDOWN (1 MINUTE)
//   void _startCountdown() {
//     _countdownTimer?.cancel();
//     _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
//       if (_state == null || _state!.isGameOver) return;
//
//       final s = _state!;
//       final left = s.secondsLeft - 1;
//
//       if (left <= 0) {
//         endGame();
//         return;
//       }
//
//       _state = s.copyWith(secondsLeft: left);
//       notifyListeners();
//     });
//   }
//
//   // MATCH RESPONSES
//   /// Visual MATCH
//   bool answerVisualMatch() {
//     if (_state == null || _state!.isGameOver) return true;
//
//     final s = _state!;
//     final isMatchCorrect = _checkVisualMatch(s);
//
//     int score = s.score;
//     int correct = s.correct;
//     int wrong = s.wrong;
//
//     if (isMatchCorrect) {
//       correct++;
//       score++;
//     } else {
//       wrong++;
//       score--;
//     }
//
//     _state = s.copyWith(
//       score: score,
//       correct: correct,
//       wrong: wrong,
//     );
//     notifyListeners();
//     return isMatchCorrect;
//   }
//
//   /// Audio MATCH
//   bool answerAudioMatch() {
//     if (_state == null || _state!.isGameOver) return true;
//
//     final s = _state!;
//     final isMatchCorrect = _checkAudioMatch(s);
//
//     int score = s.score;
//     int correct = s.correct;
//     int wrong = s.wrong;
//
//     if (isMatchCorrect) {
//       correct++;
//       score++;
//     } else {
//       wrong++;
//       score--;
//     }
//
//     _state = s.copyWith(
//       score: score,
//       correct: correct,
//       wrong: wrong,
//     );
//     notifyListeners();
//     return isMatchCorrect;
//   }
//
//   bool _checkVisualMatch(NBackState s) {
//     final n = _settings.nBack;
//     if (s.visualHistory.length <= n) return false;
//     final current = s.visualHistory.last;
//     final compare = s.visualHistory[s.visualHistory.length - 1 - n];
//     return compare == current;
//   }
//
//   bool _checkAudioMatch(NBackState s) {
//     final n = _settings.nBack;
//     if (s.audioHistory.length <= n) return false;
//     final current = s.audioHistory.last;
//     final compare = s.audioHistory[s.audioHistory.length - 1 - n];
//     return compare == current;
//   }
//
//   // -END and RESET
//   void endGame() {
//     if (_state == null) return;
//
//     _eventTimer?.cancel();
//     _countdownTimer?.cancel();
//
//     _state = _state!.copyWith(isGameOver: true);
//     notifyListeners();
//
//     _updateHighScoreIfNeeded();
//   }
//
//   void resetGame() {
//     _eventTimer?.cancel();
//     _countdownTimer?.cancel();
//     _state = null;
//     notifyListeners();
//   }
//
//   int _randomPos() {
//     final total = _settings.gridSize * _settings.gridSize;
//     return _random.nextInt(total);
//   }
// }



import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_settings.dart';
import '../models/nback_state.dart';
import '../services/audio_service.dart';

/// This is the main ViewModel for the N-back game.
/// It uses two small helper classes defined in this same file:
///  - _MatchHelper: contains pure N-back matching logic.
///  - _SettingsHelper: contains pure GameSettings update logic.
class NBackViewModel extends ChangeNotifier {
  // SharedPreferences keys
  static const _highScoreKey = 'high_score';
  static const _prefNBack = 'pref_nback';
  static const _prefTotalEvents = 'pref_total_events';
  static const _prefEventIntervalMs = 'pref_event_interval_ms';
  static const _prefGridSize = 'pref_grid_size';
  static const _prefNumLetters = 'pref_num_letters';

  // Core state
  late GameSettings _settings;
  NBackState? _state;

  // Helpers
  final Random _random = Random();
  final AudioService _audio = AudioService();
  final _MatchHelper _matchHelper = _MatchHelper();
  final _SettingsHelper _settingsHelper = _SettingsHelper();

  // Timers
  Timer? _eventTimer;
  Timer? _countdownTimer;

  // High score
  int _highScore = 0;
  int get highScore => _highScore;

  // Public getters
  GameSettings get settings => _settings;
  NBackState? get state => _state;

  bool get isGameRunning => _state != null && !_state!.isGameOver;

  NBackViewModel() {
    _settings = const GameSettings(
      nBack: 1,
      mode: StimulusMode.visual,
      gridSize: 3,
      totalEvents: 20,
      eventInterval: Duration(seconds: 2),
      numLetters: 5,
    );
    _loadHighScore();
    _loadSettings();
  }

  // ---------------------------------------------------------------------------
  // HIGH SCORE
  // ---------------------------------------------------------------------------

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt(_highScoreKey) ?? 0;
    notifyListeners();
  }

  Future<void> _updateHighScoreIfNeeded() async {
    if (_state == null) return;
    if (_state!.score <= _highScore) return;

    _highScore = _state!.score;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_highScoreKey, _highScore);
  }

  // ---------------------------------------------------------------------------
  // SETTINGS PERSISTENCE
  // ---------------------------------------------------------------------------

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final nBack = prefs.getInt(_prefNBack);
    final totalEvents = prefs.getInt(_prefTotalEvents);
    final intervalMs = prefs.getInt(_prefEventIntervalMs);
    final gridSize = prefs.getInt(_prefGridSize);
    final numLetters = prefs.getInt(_prefNumLetters);

    _settings = _settings.copyWith(
      nBack: nBack ?? _settings.nBack,
      totalEvents: totalEvents ?? _settings.totalEvents,
      eventInterval: intervalMs != null
          ? Duration(milliseconds: intervalMs)
          : _settings.eventInterval,
      gridSize: gridSize ?? _settings.gridSize,
      numLetters: numLetters ?? _settings.numLetters,
    );
    notifyListeners();
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefNBack, _settings.nBack);
    await prefs.setInt(_prefTotalEvents, _settings.totalEvents);
    await prefs.setInt(
        _prefEventIntervalMs, _settings.eventInterval.inMilliseconds);
    await prefs.setInt(_prefGridSize, _settings.gridSize);
    await prefs.setInt(_prefNumLetters, _settings.numLetters);
  }

  // ---------------------------------------------------------------------------
  // SETTINGS UPDATES (delegated to _SettingsHelper)
  // ---------------------------------------------------------------------------

  void updateMode(StimulusMode mode) {
    _settings = _settingsHelper.updateMode(_settings, mode);
    notifyListeners();
  }

  void updateN(int n) {
    _settings = _settingsHelper.updateNBack(_settings, n);
    notifyListeners();
  }

  void updateEventInterval(double seconds) {
    _settings =
        _settingsHelper.updateEventInterval(_settings, seconds);
    notifyListeners();
  }

  void updateTotalEvents(int num) {
    _settings = _settingsHelper.updateTotalEvents(_settings, num);
    notifyListeners();
  }

  void updateGridSize(int size) {
    _settings = _settingsHelper.updateGridSize(_settings, size);
    notifyListeners();
  }

  void updateNumLetters(int count) {
    _settings = _settingsHelper.updateNumLetters(_settings, count);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // GAME START
  // ---------------------------------------------------------------------------

  void startGame() {
    // Cancel any previous timers
    _eventTimer?.cancel();
    _countdownTimer?.cancel();

    final bool useVisual =
        _settings.mode == StimulusMode.visual ||
            _settings.mode == StimulusMode.dual;
    final bool useAudio =
        _settings.mode == StimulusMode.audio ||
            _settings.mode == StimulusMode.dual;

    final int? firstPos = useVisual ? _randomPos() : null;
    final String? firstLetter =
    useAudio ? _audio.randomLetter(_settings.numLetters) : null;

    _state = NBackState.initial(
      firstPos: firstPos,
      firstLetter: firstLetter,
    );

    if (useAudio && firstLetter != null) {
      _audio.speak(firstLetter);
    }

    _startCountdown();
    _startEventLoop();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // EVENTS LOOP
  // ---------------------------------------------------------------------------

  void _startEventLoop() {
    _eventTimer?.cancel();
    _eventTimer =
        Timer.periodic(_settings.eventInterval, (_) => _nextStimulus());
  }

  void _nextStimulus() {
    if (_state == null || _state!.isGameOver) return;
    final s = _state!;
    final nextEvent = s.currentEvent + 1;

    if (nextEvent > _settings.totalEvents) {
      endGame();
      return;
    }

    final bool useVisual =
        _settings.mode == StimulusMode.visual ||
            _settings.mode == StimulusMode.dual;
    final bool useAudio =
        _settings.mode == StimulusMode.audio ||
            _settings.mode == StimulusMode.dual;

    int? nextPos = s.currentPosition;
    String? nextLetter = s.currentLetter;

    final List<int> visualHistory = List<int>.from(s.visualHistory);
    final List<String> audioHistory = List<String>.from(s.audioHistory);

    if (useVisual) {
      nextPos = _randomPos();
      visualHistory.add(nextPos);
    }

    if (useAudio) {
      nextLetter = _audio.randomLetter(_settings.numLetters);
      audioHistory.add(nextLetter);
      _audio.speak(nextLetter);
    }

    _state = s.copyWith(
      currentEvent: nextEvent,
      currentPosition: nextPos,
      currentLetter: nextLetter,
      visualHistory: visualHistory,
      audioHistory: audioHistory,
    );

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // COUNTDOWN (1 MINUTE)
  // ---------------------------------------------------------------------------

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state == null || _state!.isGameOver) return;

      final s = _state!;
      final left = s.secondsLeft - 1;

      if (left <= 0) {
        endGame();
        return;
      }

      _state = s.copyWith(secondsLeft: left);
      notifyListeners();
    });
  }

  // ---------------------------------------------------------------------------
  // MATCH RESPONSES (delegated to _MatchHelper)
  // ---------------------------------------------------------------------------

  /// Visual MATCH
  bool answerVisualMatch() {
    if (_state == null || _state!.isGameOver) return true;

    final s = _state!;
    final isMatchCorrect = _matchHelper.isVisualMatch(
      state: s,
      settings: _settings,
    );

    int score = s.score;
    int correct = s.correct;
    int wrong = s.wrong;

    if (isMatchCorrect) {
      correct++;
      score++;
    } else {
      wrong++;
      score--;
    }

    _state = s.copyWith(
      score: score,
      correct: correct,
      wrong: wrong,
    );
    notifyListeners();
    return isMatchCorrect;
  }

  /// Audio MATCH
  bool answerAudioMatch() {
    if (_state == null || _state!.isGameOver) return true;

    final s = _state!;
    final isMatchCorrect = _matchHelper.isAudioMatch(
      state: s,
      settings: _settings,
    );

    int score = s.score;
    int correct = s.correct;
    int wrong = s.wrong;

    if (isMatchCorrect) {
      correct++;
      score++;
    } else {
      wrong++;
      score--;
    }

    _state = s.copyWith(
      score: score,
      correct: correct,
      wrong: wrong,
    );
    notifyListeners();
    return isMatchCorrect;
  }

  // ---------------------------------------------------------------------------
  // END & RESET
  // ---------------------------------------------------------------------------

  void endGame() {
    if (_state == null) return;

    _eventTimer?.cancel();
    _countdownTimer?.cancel();

    _state = _state!.copyWith(isGameOver: true);
    notifyListeners();

    _updateHighScoreIfNeeded();
  }

  void resetGame() {
    _eventTimer?.cancel();
    _countdownTimer?.cancel();
    _state = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // UTIL
  // ---------------------------------------------------------------------------

  int _randomPos() {
    final total = _settings.gridSize * _settings.gridSize;
    return _random.nextInt(total);
  }
}

/// ---------------------------------------------------------------------------
/// Helper class for N-back match logic
/// ---------------------------------------------------------------------------

class _MatchHelper {
  /// Check if the current visual position matches the one N steps back.
  bool isVisualMatch({
    required NBackState state,
    required GameSettings settings,
  }) {
    final n = settings.nBack;
    if (state.visualHistory.length <= n) return false;

    final current = state.visualHistory.last;
    final compare = state.visualHistory[state.visualHistory.length - 1 - n];
    return compare == current;
  }

  /// Check if the current audio letter matches the one N steps back.
  bool isAudioMatch({
    required NBackState state,
    required GameSettings settings,
  }) {
    final n = settings.nBack;
    if (state.audioHistory.length <= n) return false;

    final current = state.audioHistory.last;
    final compare = state.audioHistory[state.audioHistory.length - 1 - n];
    return compare == current;
  }
}

/// ---------------------------------------------------------------------------
/// Helper class for updating GameSettings
/// ---------------------------------------------------------------------------

class _SettingsHelper {
  GameSettings updateMode(GameSettings current, StimulusMode mode) {
    return current.copyWith(mode: mode);
  }

  GameSettings updateNBack(GameSettings current, int nBack) {
    return current.copyWith(nBack: nBack);
  }

  GameSettings updateEventInterval(GameSettings current, double seconds) {
    return current.copyWith(
      eventInterval: Duration(milliseconds: (seconds * 1000).round()),
    );
  }

  GameSettings updateTotalEvents(GameSettings current, int totalEvents) {
    return current.copyWith(totalEvents: totalEvents);
  }

  GameSettings updateGridSize(GameSettings current, int gridSize) {
    return current.copyWith(gridSize: gridSize);
  }

  GameSettings updateNumLetters(GameSettings current, int numLetters) {
    return current.copyWith(numLetters: numLetters);
  }
}

