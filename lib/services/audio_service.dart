import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService extends ChangeNotifier {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  AudioPlayer? _musicPlayer;
  AudioPlayer? _sfxPlayer;
  
  bool _isMusicEnabled = true;
  bool _isSfxEnabled = true;
  double _musicVolume = 0.5;
  double _sfxVolume = 0.7;
  
  String? _currentBackgroundMusic;
  bool _hasUserInteracted = false;
  
  bool get isMusicEnabled => _isMusicEnabled;
  bool get hasUserInteracted => _hasUserInteracted;
  bool get isSfxEnabled => _isSfxEnabled;
  double get musicVolume => _musicVolume;
  double get sfxVolume => _sfxVolume;

  // Initialize audio system
  Future<void> initialize() async {
    try {
      debugPrint('🔊 Initializing audio system...');
      _musicPlayer = AudioPlayer();
      _sfxPlayer = AudioPlayer();

      // Set music player to loop
      _musicPlayer?.setVolume(_musicVolume);
      _sfxPlayer?.setVolume(_sfxVolume);
      _musicPlayer?.setReleaseMode(ReleaseMode.loop);
      _sfxPlayer?.setReleaseMode(ReleaseMode.stop);

      await _loadSettings();
      await _updateVolumes();

      debugPrint('🔊 Audio system initialized');
      debugPrint('🔊 Music enabled: $_isMusicEnabled, SFX enabled: $_isSfxEnabled');
      debugPrint('🔊 Music volume: $_musicVolume, SFX volume: $_sfxVolume');
      debugPrint('🔊 Waiting for user interaction to play music...');

      // Don't auto-play on initialization, wait for user interaction
    } catch (e) {
      debugPrint('🔊 Audio system initialization failed: $e');
    }
  }

  // Play background music
  Future<void> playBackgroundMusic(String musicPath) async {
    if (!_isMusicEnabled || _musicPlayer == null) {
      debugPrint('🎵 Music disabled or player not initialized, skipping: $musicPath');
      return;
    }

    try {
      if (_currentBackgroundMusic != musicPath) {
        await _musicPlayer?.stop();
        await _musicPlayer?.play(AssetSource(musicPath));
        _currentBackgroundMusic = musicPath;
        _hasUserInteracted = true; // Mark user has interacted
        debugPrint('🎵 Playing background music: $musicPath');
      }
    } catch (e) {
      // Silent handling for web platform music playback failures, doesn't affect gameplay
      // Don't print errors to avoid console spam
    }
  }

  // Stop background music
  Future<void> stopBackgroundMusic() async {
    if (_musicPlayer == null) return;

    try {
      await _musicPlayer?.stop();
      _currentBackgroundMusic = null;
    } catch (e) {
      // Silent error handling
    }
  }

  // Play sound effect
  Future<void> playSfx(String sfxPath) async {
    if (!_isSfxEnabled || _sfxPlayer == null) return;

    try {
      await _sfxPlayer!.play(AssetSource(sfxPath));
      _hasUserInteracted = true; // Mark user has interacted
    } catch (e) {
      // Silent handling for web platform SFX playback failures, doesn't affect gameplay
      // Don't print errors to avoid console spam
    }
  }

  // Predefined sound effect methods
  Future<void> playClickSound() async {
    await playSfx('audio/sfx/click.mp3');
  }

  Future<void> playLevelUpSound() async {
    await playSfx('audio/sfx/levelup.mp3');
  }

  Future<void> playAchievementSound() async {
    await playSfx('audio/sfx/achievement.mp3');
  }

  Future<void> playEquipSound() async {
    await playSfx('audio/sfx/equip.mp3');
  }

  Future<void> playEnhanceSuccessSound() async {
    await playSfx('audio/sfx/enhance_success.mp3');
  }

  Future<void> playEnhanceFailSound() async {
    await playSfx('audio/sfx/enhance_fail.mp3');
  }

  Future<void> playBattleStartSound() async {
    await playSfx('audio/sfx/battle_start.mp3');
  }

  Future<void> playVictorySound() async {
    await playSfx('audio/sfx/victory.mp3');
  }

  Future<void> playDefeatSound() async {
    await playSfx('audio/sfx/defeat.mp3');
  }

  Future<void> playCoinsSound() async {
    await playSfx('audio/sfx/coins.mp3');
  }

  // Predefined background music methods
  Future<void> playMainMenuMusic() async {
    await playBackgroundMusic('audio/music/main_menu.mp3');
  }

  Future<void> playGameplayMusic() async {
    await playBackgroundMusic('audio/music/gameplay.mp3');
  }

  Future<void> playBattleMusic() async {
    await playBackgroundMusic('audio/music/battle.mp3');
  }

  // Set music enabled
  Future<void> setMusicEnabled(bool enabled) async {
    _isMusicEnabled = enabled;

    if (!enabled) {
      await stopBackgroundMusic();
    }

    await _saveSettings();
    notifyListeners();
  }

  // Set SFX enabled
  Future<void> setSfxEnabled(bool enabled) async {
    _isSfxEnabled = enabled;
    await _saveSettings();
    notifyListeners();
  }

  // Set music volume
  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    await _updateVolumes();
    await _saveSettings();
    notifyListeners();
  }

  // Set SFX volume
  Future<void> setSfxVolume(double volume) async {
    _sfxVolume = volume.clamp(0.0, 1.0);
    await _updateVolumes();
    await _saveSettings();
    notifyListeners();
  }

  // Update volume settings
  Future<void> _updateVolumes() async {
    if (_musicPlayer == null || _sfxPlayer == null) return;

    try {
      await _musicPlayer?.setVolume(_isMusicEnabled ? _musicVolume : 0.0);
      await _sfxPlayer?.setVolume(_isSfxEnabled ? _sfxVolume : 0.0);
    } catch (e) {
      // Silent error handling
    }
  }

  // Save settings
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('music_enabled', _isMusicEnabled);
      await prefs.setBool('sfx_enabled', _isSfxEnabled);
      await prefs.setDouble('music_volume', _musicVolume);
      await prefs.setDouble('sfx_volume', _sfxVolume);
    } catch (e) {
      debugPrint('Failed to save audio settings: $e');
    }
  }

  // Load settings
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isMusicEnabled = prefs.getBool('music_enabled') ?? true;
      _isSfxEnabled = prefs.getBool('sfx_enabled') ?? true;
      _musicVolume = prefs.getDouble('music_volume') ?? 0.5;
      _sfxVolume = prefs.getDouble('sfx_volume') ?? 0.7;
    } catch (e) {
      debugPrint('Failed to load audio settings: $e');
    }
  }

  // Release resources
  void disposeAudio() {
    try {
      _musicPlayer?.dispose();
      _sfxPlayer?.dispose();
      _musicPlayer = null;
      _sfxPlayer = null;
    } catch (e) {
      debugPrint('Failed to release audio resources: $e');
    }
  }

  // Pause music (for when app goes to background)
  Future<void> pauseMusic() async {
    if (_musicPlayer == null) return;

    try {
      await _musicPlayer?.pause();
    } catch (e) {
      // Silent error handling
    }
  }

  // Resume music (for when app returns to foreground)
  Future<void> resumeMusic() async {
    if (!_isMusicEnabled || _musicPlayer == null) return;

    try {
      await _musicPlayer?.resume();
    } catch (e) {
      // Silent error handling
    }
  }

  // Get current playback state
  bool get isMusicPlaying {
    return _musicPlayer != null && _musicPlayer!.state == PlayerState.playing;
  }

  // Toggle music
  Future<void> toggleMusic() async {
    await setMusicEnabled(!_isMusicEnabled);
  }

  // Toggle SFX
  Future<void> toggleSfx() async {
    await setSfxEnabled(!_isSfxEnabled);
  }
}
