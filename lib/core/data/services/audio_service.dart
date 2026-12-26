import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../utils/global_exception_handler.dart';

class AudioService {
  static AudioPlayer? _player;
  static bool _isPlaying = false;
  static bool _isProcessing = false;
  static const _volumeKey = 'ambient_volume';
  static const _storage = FlutterSecureStorage();
  static double _volume = 0.7;

  /// The playing ambient file, or null; screens listen to it.
  static final playing = ValueNotifier<String?>(null);

  static double get volume => _volume;

  static Future<void> loadVolume() async {
    try {
      final saved = double.tryParse(await _storage.read(key: _volumeKey) ?? '');
      if (saved != null) _volume = saved.clamp(0.0, 1.0);
    } catch (_) {}
  }

  /// File names under assets/sounds that are bundled with the app. The sound
  /// picker only offers these, so an option never silently does nothing.
  static Future<Set<String>> bundledSounds() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      const prefix = 'assets/sounds/';
      return {
        for (final asset in manifest.listAssets())
          if (asset.startsWith(prefix) && asset.length > prefix.length)
            asset.substring(prefix.length),
      };
    } catch (_) {
      return {};
    }
  }

  static Future<bool> isSoundAvailable(String soundFile) async {
    try {
      final testPlayer = AudioPlayer();
      await testPlayer.setSource(AssetSource('sounds/$soundFile'));
      await testPlayer.dispose();
      return true;
    } catch (e) {
      GlobalExceptionHandler.log('Sound file not available: $soundFile');
      return false;
    }
  }

  static Future<void> playAmbient(String soundFile) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final available = await isSoundAvailable(soundFile);
      if (!available) {
        GlobalExceptionHandler.log(
          'Sound asset missing: $soundFile. Skipping playback.',
        );
        return;
      }

      await _player?.stop();
      await _player?.dispose();
      _player = null;

      final newPlayer = AudioPlayer();
      await newPlayer.setSource(AssetSource('sounds/$soundFile'));
      await newPlayer.setReleaseMode(ReleaseMode.loop);
      await newPlayer.setVolume(_volume);

      _player = newPlayer;
      await _player!.resume();
      _isPlaying = true;
      playing.value = soundFile;
    } catch (e, stack) {
      await _player?.dispose();
      _player = null;
      _isPlaying = false;
      playing.value = null;
      GlobalExceptionHandler.logError(e, stack, 'playAmbient failed');
    } finally {
      _isProcessing = false;
    }
  }

  static Future<void> stopAmbient() async {
    await _player?.stop();
    await _player?.dispose();
    _player = null;
    _isPlaying = false;
    playing.value = null;
  }

  static Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _player?.setVolume(_volume);
    try {
      await _storage.write(key: _volumeKey, value: '$_volume');
    } catch (_) {}
  }

  static bool get isPlaying => _isPlaying;
  static String? get currentSound => playing.value;

  static Future<void> dispose() async {
    await stopAmbient();
  }
}
