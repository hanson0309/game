import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';
import '../models/player.dart';
import 'audio_service.dart';
import 'api_service.dart';
import 'dart:async';

class AchievementService extends ChangeNotifier {
  List<PlayerAchievement> _playerAchievements = [];
  List<String> _newlyCompletedAchievements = [];
  final ApiService _apiService = ApiService();
  Timer? _syncTimer;

  List<PlayerAchievement> get playerAchievements => _playerAchievements;
  List<String> get newlyCompletedAchievements => _newlyCompletedAchievements;

  // Get completed achievements
  List<PlayerAchievement> get completedAchievements =>
      _playerAchievements.where((pa) => pa.isCompleted).toList();

  // Get incomplete achievements
  List<PlayerAchievement> get incompleteAchievements =>
      _playerAchievements.where((pa) => !pa.isCompleted).toList();

  // Get claimable achievements
  List<PlayerAchievement> get claimableAchievements =>
      _playerAchievements.where((pa) => pa.isCompleted && !pa.isRewardClaimed).toList();

  // Initialize achievement system
  Future<void> initializeAchievements() async {
    // Try loading from cloud first
    await _loadAchievementsFromCloud();
    // If no cloud data, load from local
    if (_playerAchievements.isEmpty) {
      await _loadAchievements();
    }
    _initializeNewAchievements();
    notifyListeners();
  }

  // Load achievement data from cloud
  Future<void> _loadAchievementsFromCloud() async {
    try {
      final playerId = await _apiService.getCloudPlayerId();
      if (playerId == null) {
        debugPrint('⚠️ Player ID not obtained, will use local data to initialize achievements');
        return;
      }

      final data = await _apiService.getPlayerAchievements(playerId);
      if (data != null && data['achievements'] != null) {
        final achievementsList = data['achievements'] as List;
        _playerAchievements = achievementsList
            .map((json) => PlayerAchievement.fromJson(json))
            .toList();
        // Sync to local
        await _saveAchievements();
        debugPrint('☁️ Successfully loaded achievements from cloud: ${_playerAchievements.length} achievements');
      } else {
        debugPrint('☁️ No achievement data in cloud');
      }
    } catch (e) {
      debugPrint('❌ Failed to load achievements from cloud: $e');
    }
  }

  // Initialize new achievements (create PlayerAchievement for all predefined achievements)
  void _initializeNewAchievements() {
    for (final achievement in Achievement.allAchievements) {
      if (!_playerAchievements.any((pa) => pa.achievementId == achievement.id)) {
        _playerAchievements.add(PlayerAchievement(achievementId: achievement.id));
      }
    }
  }

  // Update achievement progress
  void updateAchievementProgress(String achievementId, int newValue) async {
    final playerAchievement = _getPlayerAchievement(achievementId);
    if (playerAchievement != null) {
      final wasJustCompleted = playerAchievement.updateProgress(newValue);
      if (wasJustCompleted) {
        _newlyCompletedAchievements.add(achievementId);
        // Play achievement completion sound
        AudioService().playAchievementSound();
        debugPrint('🏆 Achievement completed: ${playerAchievement.achievement?.name}');

        // Auto sync to cloud
        final playerId = await _apiService.getCloudPlayerId();
        if (playerId != null) {
          syncAchievementsToCloud(playerId);
        }
      }
      _saveAchievements();
      notifyListeners();
    }
  }

  // Add achievement progress
  void addAchievementProgress(String achievementId, int value) {
    final playerAchievement = _getPlayerAchievement(achievementId);
    if (playerAchievement != null) {
      final wasJustCompleted = playerAchievement.addProgress(value);
      if (wasJustCompleted) {
        _newlyCompletedAchievements.add(achievementId);
        // Play achievement completion sound
        AudioService().playAchievementSound();
        debugPrint('🏆 Achievement completed: ${playerAchievement.achievement?.name}');
      }
      _saveAchievements();
      notifyListeners();
    }
  }

  // Claim achievement reward
  Map<String, dynamic>? claimAchievementReward(String achievementId, Player player) {
    final playerAchievement = _getPlayerAchievement(achievementId);
    if (playerAchievement == null || !playerAchievement.claimReward()) {
      return null;
    }

    final achievement = playerAchievement.achievement;
    if (achievement == null) return null;

    // Apply rewards to player
    final rewards = achievement.rewards;
    final appliedRewards = <String, dynamic>{};

    if (rewards.containsKey('spiritStones')) {
      final amount = rewards['spiritStones'] as int;
      player.spiritStones += amount;
      appliedRewards['spiritStones'] = amount;
    }

    if (rewards.containsKey('cultivationPoints')) {
      final amount = rewards['cultivationPoints'] as int;
      player.cultivationPoints += amount;
      appliedRewards['cultivationPoints'] = amount;
    }

    // More reward types can be added here
    // Such as permanent attribute bonuses, special equipment, etc.

    _saveAchievements();
    notifyListeners();

    debugPrint('🎁 Claimed achievement reward: ${achievement.name} - $appliedRewards');
    return appliedRewards;
  }

  // Check player status and update related achievements
  void checkAndUpdateAchievements(Player player) {
    // Realm-related achievements
    updateAchievementProgress('first_breakthrough', player.level >= 1 ? 1 : 0);
    updateAchievementProgress('foundation_builder', player.level >= 2 ? 1 : 0);
    updateAchievementProgress('golden_core', player.level >= 3 ? 1 : 0);
    updateAchievementProgress('nascent_soul', player.level >= 4 ? 1 : 0);
    updateAchievementProgress('immortal_ascension', player.level >= 10 ? 1 : 0);

    // Cultivation count achievements (based on cultivationPoints)
    updateAchievementProgress('diligent_cultivator', player.cultivationPoints);
    updateAchievementProgress('cultivation_master', player.cultivationPoints);

    // Technique achievements
    updateAchievementProgress('technique_learner', player.learnedTechniques.isNotEmpty ? 1 : 0);
    updateAchievementProgress('technique_master', player.learnedTechniques.length);

    // Equipment achievements (temporarily disabled)
    updateAchievementProgress('first_equipment', 0);

    // Spirit stone achievements (based on total spirit stones earned, simplified to current spirit stones)
    updateAchievementProgress('spirit_collector', player.spiritStones);
  }

  // Called when battle is won
  void onBattleWon() {
    addAchievementProgress('first_victory', 1);
    addAchievementProgress('warrior', 1);
    addAchievementProgress('battle_legend', 1);
  }

  // Called when equipment is enhanced
  void onEquipmentEnhanced() {
    addAchievementProgress('equipment_enhancer', 1);
  }

  // Clear newly completed achievement notifications
  void clearNewlyCompletedAchievements() {
    _newlyCompletedAchievements.clear();
    notifyListeners();
  }

  // Get player achievement
  PlayerAchievement? _getPlayerAchievement(String achievementId) {
    try {
      return _playerAchievements.firstWhere((pa) => pa.achievementId == achievementId);
    } catch (e) {
      return null;
    }
  }

  // Save achievement data
  Future<void> _saveAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = _playerAchievements.map((pa) => pa.toJson()).toList();
    await prefs.setString('player_achievements', jsonEncode(achievementsJson));
  }

  // Load achievement data
  Future<void> _loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getString('player_achievements');

    if (achievementsJson != null) {
      try {
        final List<dynamic> achievementsList = jsonDecode(achievementsJson);
        _playerAchievements = achievementsList
            .map((json) => PlayerAchievement.fromJson(json))
            .toList();
      } catch (e) {
        debugPrint('Failed to load achievement data: $e');
        _playerAchievements = [];
      }
    } else {
      _playerAchievements = [];
    }
  }

  // Reset all achievements (for testing or restarting game)
  Future<void> resetAllAchievements() async {
    _playerAchievements.clear();
    _newlyCompletedAchievements.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('player_achievements');

    _initializeNewAchievements();
    notifyListeners();
  }

  // Get achievement completion statistics
  Map<String, int> getAchievementStats() {
    final total = Achievement.allAchievements.length;
    final completed = completedAchievements.length;
    final claimed = _playerAchievements.where((pa) => pa.isRewardClaimed).length;
    
    return {
      'total': total,
      'completed': completed,
      'claimed': claimed,
      'unclaimed': completed - claimed,
    };
  }

  // Get achievement completion statistics by type
  Map<AchievementType, Map<String, int>> getAchievementStatsByType() {
    final stats = <AchievementType, Map<String, int>>{};

    for (final type in AchievementType.values) {
      final typeAchievements = Achievement.getAchievementsByType(type);
      final completedCount = _playerAchievements
          .where((pa) => pa.isCompleted &&
                 Achievement.getAchievementById(pa.achievementId)?.type == type)
          .length;

      stats[type] = {
        'total': typeAchievements.length,
        'completed': completedCount,
      };
    }

    return stats;
  }

  // ==================== Cloud Sync Features ====================

  /// Load achievement data from cloud
  Future<void> loadAchievementsFromCloud(String playerId) async {
    try {
      debugPrint('☁️ Loading achievement data from cloud: $playerId');
      final data = await _apiService.getPlayerAchievements(playerId);

      if (data != null && data['achievements'] != null) {
        final cloudAchievements = data['achievements'] as List;
        _playerAchievements = cloudAchievements.where((achData) => achData['id'] != null).map((achData) {
          return PlayerAchievement(
            achievementId: achData['id'] as String,
            currentProgress: achData['progress'] ?? 0,
            isCompleted: achData['unlocked'] ?? false,
            isRewardClaimed: achData['claimed'] ?? false,
            completedAt: achData['unlockedAt'] != null
                ? DateTime.parse(achData['unlockedAt'])
                : null,
          );
        }).toList();

        debugPrint('✅ Loaded ${_playerAchievements.length} achievements from cloud');
        _initializeNewAchievements();
        notifyListeners();
      } else {
        debugPrint('⚠️ No achievement data in cloud, using local data');
      }
    } catch (e) {
      debugPrint('❌ Failed to load achievements from cloud: $e');
    }
  }

  /// Sync achievement data to cloud
  Future<void> syncAchievementsToCloud(String playerId) async {
    // If timer is stopped, don't sync
    if (_syncTimer == null) {
      return;
    }

    try {
      final achievementsData = _playerAchievements.map((achievement) => {
        'id': achievement.achievementId,
        'progress': achievement.currentProgress,
        'unlocked': achievement.isCompleted,
        'claimed': achievement.isRewardClaimed,
        'unlockedAt': achievement.completedAt?.toIso8601String(),
      }).toList();

      final success = await _apiService.updateAchievementProgress(playerId, achievementsData);
      if (success) {
        debugPrint('✅ Achievement data synced to cloud');
      } else {
        debugPrint('⚠️ Achievement data sync failed');
      }
    } catch (e) {
      debugPrint('❌ Failed to sync achievements to cloud: $e');
    }
  }

  /// Claim reward and sync to cloud
  Future<void> claimRewardAndSync(String playerId, String achievementId, Player player) async {
    try {
      // Claim reward locally
      claimAchievementReward(achievementId, player);

      // Sync to cloud
      final success = await _apiService.claimAchievementReward(playerId, achievementId);
      if (success) {
        debugPrint('✅ Achievement reward synced to cloud');
      }
    } catch (e) {
      debugPrint('❌ Failed to sync achievement reward: $e');
    }
  }

  /// Start auto sync (sync every 30 seconds)
  void startAutoSync(String playerId) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      syncAchievementsToCloud(playerId);
    });
    debugPrint('🔄 Achievement auto sync started');
  }

  /// Stop auto sync
  void stopAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
    debugPrint('⏹️ Achievement auto sync stopped');
  }

  @override
  void dispose() {
    stopAutoSync();
    super.dispose();
  }
}
