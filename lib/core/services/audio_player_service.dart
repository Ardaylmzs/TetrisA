import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
/// A Singleton service to manage all game audio globally.
///
/// Uses two separate [AudioPlayer] instances:
/// - One dedicated player for looping Background Music (BGM).
/// - One player for short Sound Effects (SFX) so they never interrupt the BGM.
///
/// All audio files are expected to reside in `assets/sounds/`.
class AudioPlayerService {
  // ---------------------------------------------------------------------------
  // Singleton setup
  // ---------------------------------------------------------------------------
  AudioPlayerService._internal();
  static final AudioPlayerService _instance = AudioPlayerService._internal();

  /// Returns the single global instance.
  factory AudioPlayerService() => _instance;

  // ---------------------------------------------------------------------------
  // Players
  // ---------------------------------------------------------------------------

  /// Dedicated player for background music (loops).
  final AudioPlayer _bgmPlayer = AudioPlayer();

  /// Dedicated player for sound effects (fire-and-forget).
  final AudioPlayer _sfxPlayer = AudioPlayer();

  final List<AudioPlayer> _sfxPool = [];
  int _poolIndex = 0;

  // ---------------------------------------------------------------------------
  // File-name constants (relative to assets/sounds/)
  // ---------------------------------------------------------------------------
  static const String _blockDrop = 'sounds/block_drop_effect.mp3';
  static const String _explosion = 'sounds/bum_effect.flac';
  static const String _gameControl = 'sounds/game_in_button.wav';
  static const String _gameOver = 'sounds/game_over_audio.wav';
  static const String _gameStart = 'sounds/game_start.mp3';
  static const String _levelUp = 'sounds/level_effect.wav';
  static const String _lineClear = 'sounds/line_effect.wav';
  static const String _menuButton = 'sounds/pause_effect.wav';
  static const String _menuBGM = 'sounds/menu_audio.wav';

  // ---------------------------------------------------------------------------
  // Mute / volume state
  // ---------------------------------------------------------------------------
  bool _isSfxMuted = false;
  bool _isBgmMuted = false;
  double _sfxVolume = 1.0;
  double _bgmVolume = 0.5;

  bool get isSfxMuted => _isSfxMuted;
  bool get isBgmMuted => _isBgmMuted;
  double get sfxVolume => _sfxVolume;
  double get bgmVolume => _bgmVolume;

  // ---------------------------------------------------------------------------
  // Initialization – call once at app startup (e.g. in main())
  // ---------------------------------------------------------------------------

  /// Pre-loads / caches every audio asset into memory so that subsequent
  /// playback has zero latency.
  ///
  /// ```dart
  /// void main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await AudioPlayerService().init();
  ///   runApp(const MyApp());
  /// }
  /// ```
  Future<void> init() async {
    // 1. SES MOTORU AYARLARI (iOS 'playback' hatası düzeltilmiş hali)
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          audioMode: AndroidAudioMode.normal,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback, 
          options: const {
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
      ),
    );

    // 2. HAFIZA KONTROLÜ (İşte silinmiş olma ihtimali çok yüksek olan kısım!)
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Ayarlardaki anahtarlar ('isBgmOn' ve 'isSfxOn'). Eğer yoksa true kabul et.
      final savedBgm = prefs.getBool('isBgmOn') ?? true;
      final savedSfx = prefs.getBool('isSfxOn') ?? true;

      // Kesin emirlerle motorun sessizlik durumunu başlat
      _isBgmMuted = !savedBgm;
      _isSfxMuted = !savedSfx;
      
      debugPrint('AudioPlayerService: Hafıza okundu. BGM Muted: $_isBgmMuted, SFX Muted: $_isSfxMuted');
    } catch (e) {
      debugPrint('AudioPlayerService: Hafıza okunurken hata: $e');
    }

    // 3. ARKA PLAN MÜZİĞİ HAZIRLIĞI
    _bgmPlayer.setPlayerMode(PlayerMode.mediaPlayer);

    // 4. KASMAYI ÖNLEYEN SES HAVUZU SİSTEMİ
    if (_sfxPool.isEmpty) {
      for (int i = 0; i < 5; i++) {
        final p = AudioPlayer();
        p.setPlayerMode(PlayerMode.lowLatency);
        _sfxPool.add(p);
      }
    }

    // Pre-load every sound effect into the cache so the first play is instant.
    final filesToCache = <String>[
      _blockDrop,
      _explosion,
      _gameControl,
      _gameOver,
      _gameStart,
      _levelUp,
      _lineClear,
      _menuButton,
      _menuBGM,
    ];

    for (final file in filesToCache) {
      try {
        // Creating an AssetSource triggers internal caching in audioplayers.
        final source = AssetSource(file);
        // Attempt to set + immediately stop to force the platform to decode
        // and cache the audio data.
        final tempPlayer = AudioPlayer();
        await tempPlayer.setSource(source);
        await tempPlayer.stop();
        await tempPlayer.dispose();
      } catch (e) {
        debugPrint('AudioPlayerService: failed to cache "$file" → $e');
      }
    }

    debugPrint('AudioPlayerService: all audio assets cached ✔');
  }

  // ---------------------------------------------------------------------------
  // SFX methods
  // ---------------------------------------------------------------------------

  /// Internal helper – plays a one-shot SFX file.
  Future<void> _playSfx(String assetPath) async {
    if (_isSfxMuted) return;
    try {
      _sfxPlayer.stop().ignore(); // cut any still-playing SFX
      _sfxPlayer.setVolume(_sfxVolume).ignore();
      _sfxPlayer.play(AssetSource(assetPath)).ignore();
    } catch (e) {
      debugPrint('AudioPlayerService SFX error ($assetPath): $e');
    }
  }

  /// Plays when a block settles at the bottom / on top of existing blocks.
  Future<void> playBlockDrop() => _playSfx(_blockDrop);

  /// Plays the explosion / bomb visual effect sound.
  Future<void> playExplosion() => _playSfx(_explosion);

  /// Plays for directional or rotation game controls.
  Future<void> playGameControl() => _playSfx(_gameControl);

  /// Plays when the game ends.
  Future<void> playGameOver() => _playSfx(_gameOver);

  /// Plays when transitioning to the game screen.
  Future<void> playGameStart() => _playSfx(_gameStart);

  /// Plays when the player levels up.
  Future<void> playLevelUp() => _playSfx(_levelUp);

  /// Plays when one or more lines are cleared.
  Future<void> playLineClear() => _playSfx(_lineClear);

  /// Plays for pause / menu UI interactions.
  Future<void> playMenuButton() => _playSfx(_menuButton);

  // ---------------------------------------------------------------------------
  // BGM methods
  // ---------------------------------------------------------------------------

  /// Starts the main-menu background music on an infinite loop.
  Future<void> playMenuBGM() async {
    if (_isBgmMuted) return;
    try {
      await _bgmPlayer.stop();
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(_bgmVolume);
      await _bgmPlayer.play(AssetSource(_menuBGM));
    } catch (e) {
      debugPrint('AudioPlayerService BGM error: $e');
    }
  }

  /// Stops whatever background music is currently playing.
  Future<void> stopBGM() async {
    try {
      await _bgmPlayer.stop();
    } catch (e) {
      debugPrint('AudioPlayerService stopBGM error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Volume & mute helpers (bonus – handy for settings screens)
  // ---------------------------------------------------------------------------

  /// Toggle SFX mute on / off.
  void setSfxMuted(bool isMuted) {
    _isSfxMuted = isMuted;
  }

  /// Toggle BGM mute on / off. Stops music immediately when muted.
  Future<void> setBgmMuted(bool isMuted) async {
    _isBgmMuted = isMuted;
    try {
      if (_isBgmMuted) {
        await _bgmPlayer.pause();
      } else {
        await _bgmPlayer.resume();
      }
    } catch (e) {
      debugPrint('AudioPlayerService BGM Mute error: $e');
    }
  }

  /// Set SFX volume (0.0 – 1.0).
  void setSfxVolume(double volume) {
    _sfxVolume = volume.clamp(0.0, 1.0);
  }

  /// Set BGM volume (0.0 – 1.0) and apply immediately.
  Future<void> setBgmVolume(double volume) async {
    _bgmVolume = volume.clamp(0.0, 1.0);
    await _bgmPlayer.setVolume(_bgmVolume);
  }

  // ---------------------------------------------------------------------------
  // Cleanup
  // ---------------------------------------------------------------------------

  /// Release all native audio resources. Call when the app is about to close.
  Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _sfxPlayer.dispose();
  }

}

extension on GlobalAudioScope {
  void setGlobalAudioContext(AudioContext audioContext) {}
}
