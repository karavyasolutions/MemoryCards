import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

import 'storage_service.dart';

class GameSoundService {
  static final AudioPlayer _sfx = AudioPlayer();
  static final AudioPlayer _music = AudioPlayer();
  static final FlutterTts _tts = FlutterTts();
  static const MethodChannel _vibratorChannel =
      MethodChannel('com.example.memory_cards_game/vibrator');
  static bool _ready = false;
  static bool _ttsReady = false;
  static bool _musicPlaying = false;

  static Future<void> init() async {
    if (_ready) return;
    try {
      // Media context so BGM can start without needing a Settings toggle first.
      final ctx = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
      );
      await AudioPlayer.global.setAudioContext(ctx);
      await _sfx.setReleaseMode(ReleaseMode.stop);
      await _sfx.setPlayerMode(PlayerMode.lowLatency);
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setPlayerMode(PlayerMode.mediaPlayer);
      await _music.setVolume(0.35);
      _ready = true;
    } catch (error) {
      debugPrint('Sound init failed: $error');
    }
    await _initTts();
  }

  static Future<void> _initTts() async {
    if (_ttsReady) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(1.15);
      await _tts.setVolume(1.0);
      _ttsReady = true;
    } catch (error) {
      debugPrint('TTS init failed: $error');
    }
  }

  static Future<void> startMusic({bool forceRestart = false}) async {
    await init();
    final enabled = await StorageService.getMusicEnabled();
    if (!enabled) {
      await stopMusic();
      return;
    }
    if (_musicPlaying && !forceRestart) {
      try {
        final state = _music.state;
        if (state == PlayerState.playing) return;
      } catch (_) {}
    }
    try {
      await _music.stop();
      await _music.play(AssetSource('sounds/music.wav'));
      _musicPlaying = true;
    } catch (error) {
      debugPrint('Music play failed: $error');
      _musicPlaying = false;
    }
  }

  static Future<void> stopMusic() async {
    try {
      await _music.stop();
    } catch (_) {}
    _musicPlaying = false;
  }

  static Future<void> setMusicEnabled(bool enabled) async {
    await StorageService.setMusicEnabled(enabled);
    if (enabled) {
      _musicPlaying = false;
      await startMusic(forceRestart: true);
    } else {
      await stopMusic();
    }
  }

  /// Drive the phone motor via native Android Vibrator (most reliable),
  /// then vibration plugin, then Flutter haptic fallback.
  static Future<void> _vibrateMotor({
    required int durationMs,
    required int amplitude,
  }) async {
    // 1) Native channel — works even when soft haptics are disabled in OEM settings.
    try {
      await _vibratorChannel.invokeMethod<void>('vibrate', {
        'durationMs': durationMs,
        'amplitude': amplitude,
      });
      return;
    } catch (error) {
      debugPrint('Native vibrator failed: $error');
    }

    // 2) vibration package
    try {
      final hasAmplitude = await Vibration.hasAmplitudeControl();
      if (hasAmplitude) {
        await Vibration.vibrate(duration: durationMs, amplitude: amplitude);
      } else {
        await Vibration.vibrate(duration: durationMs);
      }
      return;
    } catch (error) {
      debugPrint('Plugin vibrate failed: $error');
    }

    // 3) Last resort
    try {
      await HapticFeedback.vibrate();
    } catch (error) {
      debugPrint('Haptic fallback failed: $error');
    }
  }

  static Future<void> vibrateLight() async {
    if (!(await StorageService.getVibrationEnabled())) return;
    // Noticeable short pulse on card flip.
    await _vibrateMotor(durationMs: 60, amplitude: 200);
  }

  static Future<void> vibrateMedium() async {
    if (!(await StorageService.getVibrationEnabled())) return;
    // Stronger pulse for wrong moves / settings preview.
    await _vibrateMotor(durationMs: 120, amplitude: 255);
  }

  static Future<void> playMatch() async {
    await init();
    await vibrateLight();
    if (!(await StorageService.getSoundEnabled())) return;
    try {
      await _sfx.stop();
      await _sfx.play(AssetSource('sounds/match.wav'));
    } catch (error) {
      debugPrint('Match sound failed: $error');
      SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> playWrong() async {
    await init();
    await vibrateMedium();
    if (!(await StorageService.getSoundEnabled())) return;
    try {
      await _sfx.stop();
      await _sfx.play(AssetSource('sounds/wrong.wav'));
    } catch (error) {
      debugPrint('Wrong sound failed: $error');
      SystemSound.play(SystemSoundType.alert);
    }
  }

  /// Speak a short praise line (e.g. "Awesome!") alongside on-screen text.
  static Future<void> speakPraise(String phrase) async {
    await init();
    if (!(await StorageService.getSoundEnabled())) return;
    await _initTts();
    if (!_ttsReady) return;
    try {
      await _tts.stop();
      await _tts.speak(phrase);
    } catch (error) {
      debugPrint('Praise speak failed: $error');
    }
  }

  /// Stop any in-progress praise voice (e.g. after a wrong move).
  static Future<void> stopPraise() async {
    if (!_ttsReady) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
