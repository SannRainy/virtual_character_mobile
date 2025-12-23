import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TtsState { playing, stopped, paused, continued }

final ttsServiceProvider = Provider((ref) => TTSService());

class TTSService {
  final FlutterTts _tts = FlutterTts();
  TtsState _ttsState = TtsState.stopped;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _tts.setLanguage("id-ID");
    await _tts.setSpeechRate(0.4);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _tts.setStartHandler(() {
      _ttsState = TtsState.playing;
    });

    _tts.setCompletionHandler(() {
      _ttsState = TtsState.stopped;
    });

    _tts.setErrorHandler((msg) {
      _ttsState = TtsState.stopped;
    });

    _isInitialized = true;
  }

  Future<void> speak(String text) async {
    await initialize();

    if (_ttsState == TtsState.playing) {
      await _tts.stop();
    }

    await _tts.speak(text);
    _ttsState = TtsState.playing;
  }

  Future<void> stop() async {
    await _tts.stop();
    _ttsState = TtsState.stopped;
  }

  Future<void> pause() async {
    await _tts.pause();
    _ttsState = TtsState.paused;
  }

  Future<void> resume() async {
    await _tts.speak(""); // Resume by speaking empty string
    _ttsState = TtsState.continued;
  }

  Future<List<String>> getAvailableLanguages() async {
    await initialize();
    return await _tts.getLanguages;
  }

  Future<void> setLanguage(String languageCode) async {
    await initialize();
    await _tts.setLanguage(languageCode);
  }

  Future<void> setRate(double rate) async {
    await initialize();
    await _tts.setSpeechRate(rate);
  }

  Future<void> setVolume(double volume) async {
    await initialize();
    await _tts.setVolume(volume);
  }

  Future<void> setPitch(double pitch) async {
    await initialize();
    await _tts.setPitch(pitch);
  }

  TtsState get state => _ttsState;

  Future<bool> isLanguageAvailable(String language) async {
    final languages = await getAvailableLanguages();
    return languages.contains(language);
  }
}