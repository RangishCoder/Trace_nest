import 'package:just_audio/just_audio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─────────────────────────────────────────────
//  AudioService – plays letter pronunciations
//  and UI sound effects via just_audio.
//  Audio files should be placed in assets/audio/
// ─────────────────────────────────────────────
class AudioService {
  AudioService._();

  static final AudioPlayer _player = AudioPlayer();
  static bool _enabled = true;

  static void setEnabled(bool enabled) => _enabled = enabled;

  /// Play a letter pronunciation audio file
  static Future<void> playLetter(String assetPath) async {
    if (!_enabled) return;
    try {
      await _player.stop();
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (e) {
      // Audio file missing – silently ignore during development
      // ignore: avoid_print
      print('[AudioService] Could not play $assetPath: $e');
    }
  }

  /// Play a short success chime
  static Future<void> playSuccess() async {
    if (!_enabled) return;
    try {
      await _player.stop();
      await _player.setAsset('assets/audio/success.mp3');
      await _player.play();
    } catch (_) {}
  }

  /// Play a celebration fanfare
  static Future<void> playCelebration() async {
    if (!_enabled) return;
    try {
      await _player.stop();
      await _player.setAsset('assets/audio/celebration.mp3');
      await _player.play();
    } catch (_) {}
  }

  /// Play a button tap sound
  static Future<void> playTap() async {
    if (!_enabled) return;
    try {
      await _player.stop();
      await _player.setAsset('assets/audio/tap.mp3');
      await _player.play();
    } catch (_) {}
  }

  static void dispose() => _player.dispose();
}

// Riverpod provider
final audioServiceProvider = Provider<AudioService>((_) => AudioService._());
