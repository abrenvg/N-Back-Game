import 'dart:math';
import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  final FlutterTts _tts = FlutterTts();
  final List<String> _letters = ["A", "B", "C", "D", "E", "H","J","K","M","R"];
  final Random _random = Random();

  Future<void> speak(String letter) async {
    await _tts.setSpeechRate(0.4);
    await _tts.setPitch(1.0);
    await _tts.speak(letter);
  }

  /// Returns a random letter from the first [activeCount] letters.
  String randomLetter(int activeCount) {
    final maxCount = activeCount.clamp(1, _letters.length);
    return _letters[_random.nextInt(maxCount)];
  }
}
