import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioPlayerProvider = Provider((ref) => AudioPlayerService());

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  PlayerState _state = PlayerState.stopped;
  double _volume = 1.0;

  Future<void> play(String url) async {
    try {
      await _player.play(UrlSource(url));
      _state = PlayerState.playing;
    } catch (e) {
      print('Error playing audio: $e');
      rethrow;
    }
  }

  Future<void> playLocal(String path) async {
    try {
      await _player.play(DeviceFileSource(path));
      _state = PlayerState.playing;
    } catch (e) {
      print('Error playing local audio: $e');
      rethrow;
    }
  }

  Future<void> pause() async {
    await _player.pause();
    _state = PlayerState.paused;
  }

  Future<void> resume() async {
    await _player.resume();
    _state = PlayerState.playing;
  }

  Future<void> stop() async {
    await _player.stop();
    _state = PlayerState.stopped;
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Stream<Duration> get onPositionChanged => _player.onPositionChanged;
  Stream<Duration> get onDurationChanged => _player.onDurationChanged;
  Stream<PlayerState> get onPlayerStateChanged => _player.onPlayerStateChanged;

  PlayerState get state => _state;
  double get volume => _volume;

  void dispose() {
    _player.dispose();
  }
}