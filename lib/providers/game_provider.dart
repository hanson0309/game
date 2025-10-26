import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player.dart';
import '../models/technique.dart';
import '../models/equipment_item.dart';
import '../services/achievement_service.dart';
import '../services/audio_service.dart';
import '../services/task_service.dart';
import '../services/battle_service.dart';
import '../services/api_service.dart';
import '../models/battle.dart';

class GameProvider extends ChangeNotifier {
  Player? _player;
  Timer? _autoTrainingTimer;
  Timer? _gameTickTimer;
  Timer? _cloudSyncTimer; // 云端同步定时器
  bool _playerDataChanged = false; // 玩家数据是否变化
  List<Map<String, dynamic>> _offlineQueue = []; // 离线更新队列
  AchievementService? _achievementService;
  TaskService? _taskService;
  BattleService? _battleService;
  int _cultivationCount = 0; // 修炼次数计数器
  int _onlineTimeSeconds = 0; // 在线时长（秒）
  
  // 每日计数器
  int _dailyCultivationCount = 0;
  int _dailyShopPurchases = 0;
  int _dailyItemUses = 0;
  int _todayOnlineMinutes = 0;
  DateTime? _lastDailyReset;
  
  // 每周计数器
  int _weeklyCultivationCount = 0;
  int _weeklyLayersBroken = 0;
  int _weeklyTechniquesLearned = 0;
  int _weeklyShopPurchases = 0;
  int _weeklyItemUses = 0;
  int _weekOnlineMinutes = 0;
  DateTime? _lastWeeklyReset;
  
  // 全局装备背包
  List<EquipmentItem> _globalInventory = [];
  
  // 装备栏数据 - 8个槽位
  List<EquipmentItem?> _equippedItems = List.filled(8, null);
  
  // 道具背包
  Map<String, int> _itemInventory = {};
  
  Player? get player => _player;
  bool get isGameStarted => _player != null;
  List<EquipmentItem> get globalInventory => _globalInventory;
  List<EquipmentItem?> get equippedItems => _equippedItems;
  Map<String, int> get itemInventory => _itemInventory;
  
  // 设置成就服务
  void setAchievementService(AchievementService achievementService) {
    _achievementService = achievementService;
  }

  // 设置任务服务
  void setTaskService(TaskService taskService) {
    _taskService = taskService;
  }

  // 设置战斗服务
  void setBattleService(BattleService battleService) {
    _battleService = battleService;
    // 设置战斗胜利回调
    _battleService!.onBattleWon = _onBattleWon;
    // 设置战斗结束回调
    _battleService!.onBattleEnd = _onBattleEnd;
  }

  // 检查并重置每日计数器
  void _checkAndResetDailyCounters() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (_lastDailyReset == null || _lastDailyReset!.isBefore(today)) {
      _dailyCultivationCount = 0;
      _dailyShopPurchases = 0;
      _dailyItemUses = 0;
      _todayOnlineMinutes = 0;
      _lastDailyReset = today;
      debugPrint('🔄 每日计数器已重置');
    }
  }

  // 检查并重置每周计数器
  void _checkAndResetWeeklyCounters() {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    
    if (_lastWeeklyReset == null || _lastWeeklyReset!.isBefore(weekStart)) {
      _weeklyCultivationCount = 0;
      _weeklyLayersBroken = 0;
      _weeklyTechniquesLearned = 0;
      _weeklyShopPurchases = 0;
      _weeklyItemUses = 0;
      _weekOnlineMinutes = 0;
      _lastWeeklyReset = weekStart;
      debugPrint('🔄 每周计数器已重置');
    }
  }

  // 战斗胜利回调
  void _onBattleWon() {
    if (_player == null) return;
    
    debugPrint('🏆 战斗胜利！更新成就和任务进度');
    
    // 更新成就进度
    _achievementService?.onBattleWon();
    if (_player != null) {
      _achievementService?.checkAndUpdateAchievements(_player!);
    }
    
    // 更新任务进度
    _taskService?.addTaskProgress('battle_count', 1);
  }

  // 战斗结束回调
  void _onBattleEnd(BattleData battleData) {
    if (_player == null) return;
    
    debugPrint('⚔️ 战斗结束，同步战斗数据');
    debugPrint('🩸 战斗后生命值: ${_player!.currentHealth}/${_player!.actualMaxHealth}');
    debugPrint('🩸 战斗数据中的生命值: ${battleData.player.currentHealth}/${battleData.player.actualMaxHealth}');
    
    // 强制同步战斗数据，确保生命值正确
    if (battleData.player.currentHealth != _player!.currentHealth) {
      debugPrint('🔄 检测到生命值不同步，强制同步');
      _player!.currentHealth = battleData.player.currentHealth;
    }
    
    // 由于战斗中使用的是同一个Player对象，生命值等已经是最新的
    // 这里主要处理掉落物品和保存数据
    
    // 如果战斗胜利，处理掉落物品
    if (battleData.state == BattleState.victory && battleData.result != null) {
      final result = battleData.result!;
      
      // 添加掉落物品到背包
      for (final itemName in result.itemsDropped) {
        // 创建装备物品并添加到背包
        final equipment = _createEquipmentFromDrop(itemName);
        if (equipment != null) {
          addEquipmentToInventory(equipment);
          debugPrint('🎒 战斗掉落装备已添加: ${equipment.name}');
        }
      }
      
      debugPrint('💰 战斗奖励: 经验+${result.expGained}, 灵石+${result.spiritStonesGained}');
      if (result.itemsDropped.isNotEmpty) {
        debugPrint('🎁 掉落物品: ${result.itemsDropped.join(', ')}');
      }
    }
    
    _saveGameData();
    notifyListeners();
  }

  // 从掉落物品名称创建装备
  EquipmentItem? _createEquipmentFromDrop(String itemName) {
    // 根据物品名称创建对应的装备
    switch (itemName) {
      case '铁剑':
        return EquipmentItem('铁剑', '攻击力 +15', Icons.flash_on, Colors.grey, 1, attackBonus: 15);
      case '钢剑':
        return EquipmentItem('钢剑', '攻击力 +25', Icons.flash_on, Colors.blue, 2, attackBonus: 25);
      case '皮甲':
        return EquipmentItem('皮甲', '防御力 +12', Icons.shield, Colors.brown, 2, defenseBonus: 12);
      case '铁甲':
        return EquipmentItem('铁甲', '防御力 +20', Icons.shield, Colors.grey, 3, defenseBonus: 20);
      case '法师袍':
        return EquipmentItem('法师袍', '法力值 +30', Icons.auto_awesome, Colors.purple, 3, manaBonus: 30);
      default:
        // 默认创建一个通用装备
        return EquipmentItem(itemName, '神秘装备', Icons.help, Colors.orange, 1, attackBonus: 5);
    }
  }

  // 学习功法
  bool learnTechnique(String techniqueId, {bool skipCostCheck = false}) {
    if (_player == null) return false;
    
    // 检查并重置计数器
    _checkAndResetWeeklyCounters();
    
    debugPrint('🔍 尝试学习功法: $techniqueId, skipCostCheck: $skipCostCheck');
    debugPrint('🔍 当前已学功法数量: ${_player!.learnedTechniques.length}');
    
    final success = _player!.learnTechnique(techniqueId, skipCostCheck: skipCostCheck);
    if (success) {
      debugPrint('📚 学习功法成功: $techniqueId ${skipCostCheck ? "(商店购买)" : ""}');
      debugPrint('📚 当前已学功法列表:');
      _player!.learnedTechniques.forEach((tech) {
        final technique = tech.technique;
        if (technique != null) {
          debugPrint('   - ${technique.name} (ID: ${tech.techniqueId}): 等级 ${tech.level}');
        }
      });
      
      // 更新每周功法学习计数
      _weeklyTechniquesLearned++;
      
      // 更新成就和任务进度
      _achievementService?.checkAndUpdateAchievements(_player!);
      _taskService?.updateTaskProgress('technique_count', _player!.learnedTechniques.length);
      _taskService?.updateTaskProgress('technique_learn_week', _weeklyTechniquesLearned);
      
      // 标记数据已变化，触发云端同步
      _markPlayerDataChanged();
      _saveGameData();
      notifyListeners();
    } else {
      debugPrint('❌ 学习功法失败: $techniqueId');
    }
    
    return success;
  }

  // 测试方法：手动减少生命值（用于调试）
  void testReduceHealth(double amount) {
    if (_player == null) return;
    
    final oldHealth = _player!.currentHealth;
    _player!.currentHealth = (_player!.currentHealth - amount).clamp(0, _player!.actualMaxHealth);
    
    debugPrint('🧪 测试减少生命值: $oldHealth -> ${_player!.currentHealth}');
    _saveGameData();
    notifyListeners();
  }

  // 初始化游戏
  Future<void> initializeGame() async {
    try {
      debugPrint('🎮 开始初始化游戏...');
      // 先尝试从云端加载玩家数据
      await _loadGameDataFromCloud();
      // 如果云端没有数据，再从本地加载
      if (_player == null) {
        await _loadGameData();
      }
      await _loadOfflineQueue(); // 加载离线队列
      debugPrint('🎮 游戏数据加载完成，玩家: ${_player?.name}');
      
      // 为测试添加经验丹和灵石（如果没有的话）
      if (getItemCount('经验丹') == 0) {
        addItemToInventory('经验丹', 10);
        _player!.spiritStones += 1000; // 添加1000灵石用于测试制作功能
        debugPrint('🎮 已添加 10 个经验丹和 1000 灵石用于测试');
      }
      
      _startGameTick();
      _startAutoTraining(); // 自动开始修炼
      startCloudAutoSync(); // 启动云端自动同步
      debugPrint('🎮 游戏初始化完成');
    } catch (e) {
      debugPrint('🎮 游戏初始化失败: $e');
      // 如果初始化失败，创建默认玩家
      await createNewPlayer('修仙者');
    }
  }

  // 从云端加载玩家数据
  Future<void> _loadGameDataFromCloud() async {
    try {
      final apiService = ApiService();
      final playerId = await apiService.getCloudPlayerId();
      
      if (playerId == null) {
        debugPrint('⚠️ 未获取到玩家ID，跳过云端加载');
        return;
      }

      final playerData = await apiService.getPlayerInfo(playerId);
      if (playerData != null && playerData['player'] != null) {
        final player = playerData['player'];
        
        // 创建 Player 对象
        _player = Player(
          name: player['name'] ?? '修仙者',
          level: player['level'] ?? 1,
          currentExp: player['currentExp'] ?? 0,
          totalExp: player['totalExp'] ?? 0,
          spiritStones: player['spiritStones'] ?? 0,
        );
        
        // 恢复其他属性
        if (player['currentHealth'] != null) {
          _player!.currentHealth = (player['currentHealth'] as num).toDouble();
        }
        if (player['currentMana'] != null) {
          _player!.currentMana = (player['currentMana'] as num).toDouble();
        }
        if (player['cultivationPoints'] != null) {
          _player!.cultivationPoints = player['cultivationPoints'] as int;
        }
        
        // 加载装备背包
        if (player['equipment'] != null) {
          try {
            final equipmentList = player['equipment'] as List;
            _globalInventory = equipmentList
                .map((e) => EquipmentItem.fromJson(e as Map<String, dynamic>))
                .toList();
            debugPrint('☁️ 从云端加载装备背包: ${_globalInventory.length} 件装备');
          } catch (e) {
            debugPrint('⚠️ 加载装备背包失败: $e');
            _globalInventory = [];
          }
        } else {
          _globalInventory = [];
        }
        
        // 加载装备栏
        if (player['equipped'] != null) {
          try {
            final equippedList = player['equipped'] as List;
            final loadedItems = equippedList
                .map((e) => e != null ? EquipmentItem.fromJson(e as Map<String, dynamic>) : null)
                .toList();
            
            // 确保装备栏长度为8，如果不足则补null
            _equippedItems = List.filled(8, null);
            for (int i = 0; i < loadedItems.length && i < 8; i++) {
              _equippedItems[i] = loadedItems[i];
            }
            final equippedCount = _equippedItems.where((e) => e != null).length;
            debugPrint('☁️ 从云端加载装备栏: $equippedCount 件装备');
          } catch (e) {
            debugPrint('⚠️ 加载装备栏失败: $e');
            _equippedItems = List.filled(8, null);
          }
        } else {
          _equippedItems = List.filled(8, null);
        }
        
        // 加载道具背包
        if (player['items'] != null) {
          try {
            _itemInventory = Map<String, int>.from(player['items'] as Map);
            debugPrint('☁️ 从云端加载道具背包: ${_itemInventory.length} 种道具');
            _itemInventory.forEach((key, value) {
              debugPrint('   - $key: $value 个');
            });
          } catch (e) {
            debugPrint('⚠️ 加载道具背包失败: $e');
            _itemInventory = {};
          }
        } else {
          debugPrint('⚠️ 云端没有道具数据');
          _itemInventory = {};
        }
        
        // 从云端加载成就和任务数据
        debugPrint('📥 开始从云端加载成就和任务数据...');
        if (_achievementService != null) {
          await _achievementService!.loadAchievementsFromCloud(playerId);
          debugPrint('✅ 成就数据已从云端加载');
        }
        
        if (_taskService != null) {
          await _taskService!.loadTasksFromCloud(playerId);
          debugPrint('✅ 任务数据已从云端加载');
        }
        
        // 同步到本地
        await _saveGameData();
        debugPrint('☁️ 从云端加载玩家数据成功: ${_player!.name}, 等级: ${_player!.level}');
      } else {
        debugPrint('☁️ 云端暂无玩家数据');
      }
    } catch (e) {
      debugPrint('❌ 从云端加载玩家数据失败: $e');
    }
  }

  // 从云端数据初始化游戏
  Future<void> initializeFromCloud(Map<String, dynamic> cloudData) async {
    try {
      debugPrint('☁️ 从云端初始化游戏数据');
      
      final playerData = cloudData['player'];
      final playerId = playerData['playerId'];
      
      // 保存云端玩家ID
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cloud_player_id', playerId);
      await prefs.setString('player_name', playerData['name'] ?? '修仙者');
      
      // 从云端获取完整的玩家数据
      final apiService = ApiService();
      debugPrint('🔍 准备获取玩家完整数据，playerId: $playerId');
      final fullPlayerData = await apiService.getPlayerInfo(playerId);
      
      debugPrint('🔍 getPlayerInfo返回结果: ${fullPlayerData != null ? "有数据" : "null"}');
      if (fullPlayerData != null) {
        debugPrint('🔍 返回数据的keys: ${fullPlayerData.keys.toList()}');
      }
      
      if (fullPlayerData != null) {
        final player = fullPlayerData;
        
        // 创建 Player 对象，使用云端的完整数据
        _player = Player(
          name: player['name'] ?? playerData['name'],
          level: player['level'] ?? 1,
          currentLayer: player['currentLayer'] ?? 1,  // 读取当前层数
          currentExp: player['currentExp'] ?? 0,
          totalExp: player['totalExp'] ?? 100,
          spiritStones: player['spiritStones'] ?? 0,
        );
        
        // 恢复其他属性
        if (player['currentHealth'] != null) {
          _player!.currentHealth = (player['currentHealth'] as num).toDouble();
        }
        if (player['currentMana'] != null) {
          _player!.currentMana = (player['currentMana'] as num).toDouble();
        }
        if (player['cultivationPoints'] != null) {
          _player!.cultivationPoints = player['cultivationPoints'] as int;
        }
        
        // 加载装备背包
        if (player['equipment'] != null) {
          try {
            final equipmentList = player['equipment'] as List;
            _globalInventory = equipmentList
                .map((e) => EquipmentItem.fromJson(e as Map<String, dynamic>))
                .toList();
            debugPrint('☁️ 从云端加载装备背包: ${_globalInventory.length} 件装备');
          } catch (e) {
            debugPrint('⚠️ 加载装备背包失败: $e，使用默认装备');
            _globalInventory = [
              EquipmentItem('新手剑', '攻击力 +10', Icons.flash_on, Colors.green, 1, attackBonus: 10),
              EquipmentItem('布甲', '防御力 +8', Icons.shield, Colors.blue, 2, defenseBonus: 8),
              EquipmentItem('法师帽', '法力值 +15', Icons.auto_awesome, Colors.purple, 3, manaBonus: 15),
            ];
          }
        } else {
          debugPrint('⚠️ 云端没有装备数据，使用默认装备');
          _globalInventory = [
            EquipmentItem('新手剑', '攻击力 +10', Icons.flash_on, Colors.green, 1, attackBonus: 10),
            EquipmentItem('布甲', '防御力 +8', Icons.shield, Colors.blue, 2, defenseBonus: 8),
            EquipmentItem('法师帽', '法力值 +15', Icons.auto_awesome, Colors.purple, 3, manaBonus: 15),
          ];
        }
        
        // 加载装备栏
        if (player['equipped'] != null) {
          try {
            final equippedList = player['equipped'] as List;
            final loadedItems = equippedList
                .map((e) => e != null ? EquipmentItem.fromJson(e as Map<String, dynamic>) : null)
                .toList();
            
            // 确保装备栏长度为8，如果不足则补null
            _equippedItems = List.filled(8, null);
            for (int i = 0; i < loadedItems.length && i < 8; i++) {
              _equippedItems[i] = loadedItems[i];
            }
            final equippedCount = _equippedItems.where((e) => e != null).length;
            debugPrint('☁️ 从云端加载装备栏: $equippedCount 件装备');
          } catch (e) {
            debugPrint('⚠️ 加载装备栏失败: $e');
            _equippedItems = List.filled(8, null);
          }
        } else {
          _equippedItems = List.filled(8, null);
        }
        
        // 加载道具背包
        if (player['items'] != null) {
          try {
            _itemInventory = Map<String, int>.from(player['items'] as Map);
            debugPrint('☁️ 从云端加载道具背包: ${_itemInventory.length} 种道具');
            _itemInventory.forEach((key, value) {
              debugPrint('   - $key: $value 个');
            });
          } catch (e) {
            debugPrint('⚠️ 加载道具背包失败: $e');
            _itemInventory = {};
          }
        } else {
          debugPrint('⚠️ 云端没有道具数据，添加初始道具');
          _itemInventory = {};
          addItemToInventory('经验丹', 10);
          _player!.spiritStones += 1000;
        }
        
        // 加载功法数据
        debugPrint('🔍 检查云端功法数据...');
        debugPrint('🔍 player[learnedTechniques] = ${player['learnedTechniques']}');
        if (player['learnedTechniques'] != null) {
          try {
            final techniquesList = player['learnedTechniques'] as List;
            debugPrint('🔍 techniquesList 长度: ${techniquesList.length}');
            debugPrint('🔍 techniquesList 内容: $techniquesList');
            
            _player!.learnedTechniques = techniquesList
                .map((t) => LearnedTechnique.fromJson(t as Map<String, dynamic>))
                .toList();
            debugPrint('☁️ 从云端加载功法: ${_player!.learnedTechniques.length} 个');
            _player!.learnedTechniques.forEach((tech) {
              final technique = tech.technique;
              if (technique != null) {
                debugPrint('   - ${technique.name}: 等级 ${tech.level}');
              } else {
                debugPrint('   - ⚠️ 未找到功法定义: ${tech.techniqueId}');
              }
            });
          } catch (e) {
            debugPrint('⚠️ 加载功法数据失败: $e');
            _player!.learnedTechniques = [];
          }
        } else {
          debugPrint('⚠️ 云端没有功法数据，初始化为空数组');
          _player!.learnedTechniques = [];
          // 标记需要同步，将空数组同步到云端
          _markPlayerDataChanged();
        }
        
        // 从云端加载成就和任务数据
        debugPrint('📥 开始从云端加载成就和任务数据...');
        if (_achievementService != null) {
          await _achievementService!.loadAchievementsFromCloud(playerId);
          debugPrint('✅ 成就数据已从云端加载');
        }
        
        if (_taskService != null) {
          await _taskService!.loadTasksFromCloud(playerId);
          debugPrint('✅ 任务数据已从云端加载');
        }
        
        // 只有成功加载云端数据后才保存到本地
        await _saveGameData();
        debugPrint('💾 已将云端数据同步到本地');
        
        // 启动游戏循环和自动同步
        _startGameTick();
        _startAutoTraining();
        startCloudAutoSync(); // 启动云端自动同步
        
        debugPrint('✅ 云端数据初始化完成，玩家: ${_player!.name}');
      } else {
        // 如果获取完整数据失败，不要保存数据，避免覆盖云端数据
        debugPrint('❌ 无法获取完整玩家数据，请检查网络连接');
        debugPrint('⚠️ 为避免覆盖云端数据，将不保存本地数据，也不启动自动同步');
        
        // 使用登录返回的基本数据临时初始化（仅用于显示，不保存）
        _player = Player(
          name: playerData['name'] ?? '修仙者',
          level: playerData['level'] ?? 1,
          currentExp: 0,
          totalExp: 100,
          spiritStones: 1000,
        );
        
        _globalInventory = [
          EquipmentItem('新手剑', '攻击力 +10', Icons.flash_on, Colors.green, 1, attackBonus: 10),
          EquipmentItem('布甲', '防御力 +8', Icons.shield, Colors.blue, 2, defenseBonus: 8),
          EquipmentItem('法师帽', '法力值 +15', Icons.auto_awesome, Colors.purple, 3, manaBonus: 15),
        ];
        _equippedItems = List.filled(8, null);
        _itemInventory = {};
        addItemToInventory('经验丹', 10);
        
        // 尝试加载成就和任务
        if (_achievementService != null) {
          await _achievementService!.loadAchievementsFromCloud(playerId);
        }
        if (_taskService != null) {
          await _taskService!.loadTasksFromCloud(playerId);
        }
        
        // 只启动游戏循环，不启动自动同步
        _startGameTick();
        _startAutoTraining();
        
        debugPrint('⚠️ 游戏以临时数据启动，请检查网络后重新登录以加载完整数据');
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('❌ 云端数据初始化失败: $e');
      rethrow;
    }
  }

  // 创建新角色
  Future<void> createNewPlayer(String name) async {
    _player = Player(name: name);
    
    // 保存玩家名字到SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_name', name);
    debugPrint('💾 保存玩家名字: $name');
    
    // 添加一些初始装备到背包
    _globalInventory = [
      EquipmentItem('新手剑', '攻击力 +10', Icons.flash_on, Colors.green, 1, attackBonus: 10),
      EquipmentItem('布甲', '防御力 +8', Icons.shield, Colors.blue, 2, defenseBonus: 8),
      EquipmentItem('法师帽', '法力值 +15', Icons.auto_awesome, Colors.purple, 3, manaBonus: 15),
    ];
    
    // 添加测试用的经验丹和灵石
    addItemToInventory('经验丹', 10);
    _player!.spiritStones += 1000; // 添加1000灵石用于测试制作功能
    debugPrint('🎮 已添加 10 个经验丹和 1000 灵石用于测试');
    
    await _saveGameData();
    notifyListeners();
  }

  // 开始/停止自动修炼
  void toggleAutoTraining() {
    if (_player == null) return;

    _player!.isAutoTraining = !_player!.isAutoTraining;
    
    if (_player!.isAutoTraining) {
      _startAutoTraining();
    } else {
      _stopAutoTraining();
    }
    
    _saveGameData();
    notifyListeners();
  }

  // 手动修炼一次
  void manualTrain() {
    if (_player == null) return;
    
    // 检查并重置计数器
    _checkAndResetDailyCounters();
    _checkAndResetWeeklyCounters();
    
    final oldLevel = _player!.level;
    final oldLayer = _player!.currentLayer;
    final baseExpGained = _player!.trainOnce();
    // 应用功法加成
    final actualExpGained = (baseExpGained * _player!.expBonusMultiplier).round();
    
    // 更新修炼计数
    _player!.cultivationCount++;
    _dailyCultivationCount++;
    _weeklyCultivationCount++;
    
    // 标记数据已变化
    _markPlayerDataChanged();
    
    // 检查是否突破了
    if (_player!.level > oldLevel || _player!.currentLayer > oldLayer) {
      // 播放升级音效
      AudioService().playLevelUpSound();
      
      // 如果层数突破了
      if (_player!.currentLayer != oldLayer || _player!.level > oldLevel) {
        _weeklyLayersBroken++;
      }
      
      debugPrint('🎉 境界突破！当前境界: ${_player!.fullRealmName}');
      
      // 同步玩家数据到云端
      _syncPlayerDataToCloud();
    }
    
    // 给功法增加经验
    for (final learnedTech in _player!.learnedTechniques) {
      if (learnedTech.technique?.type == TechniqueType.cultivation) {
        learnedTech.addExperience(1);
      }
    }
    
    // 更新成就进度
    _achievementService?.checkAndUpdateAchievements(_player!);
    
    // 更新任务进度 - 修炼相关
    _taskService?.updateTaskProgress('cultivation_count', _player!.cultivationCount);
    _taskService?.updateTaskProgress('cultivation_today', _dailyCultivationCount);
    _taskService?.updateTaskProgress('cultivation_week', _weeklyCultivationCount);
    
    // 更新任务进度 - 境界相关
    _taskService?.updateTaskProgress('level_reach', _player!.level);
    _taskService?.updateTaskProgress('layer_reach', _player!.currentLayer);
    _taskService?.updateTaskProgress('total_layers', _player!.totalLayersBroken);
    _taskService?.updateTaskProgress('layers_week', _weeklyLayersBroken);
    
    _saveGameData();
    notifyListeners();
    
    debugPrint('修炼获得 $actualExpGained 经验值 (基础: $baseExpGained, 加成: ${(_player!.expBonusMultiplier * 100).toInt()}%)');
  }

  // 开始自动修炼
  void _startAutoTraining() {
    _stopAutoTraining(); // 先停止之前的定时器
    
    if (_player != null) {
      _player!.isAutoTraining = true; // 确保自动修炼开启
    }
    
    _autoTrainingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // 检查Provider是否还有监听器，避免在Widget销毁后调用notifyListeners
      if (!hasListeners) {
        timer.cancel();
        return;
      }
      
      if (_player != null && _player!.isAutoTraining) {
        final oldLevel = _player!.level;
        _player!.trainOnce();
        
        // 标记数据已变化
        _markPlayerDataChanged();
        
        // 检查是否升级了
        if (_player!.level > oldLevel) {
          // 播放升级音效
          AudioService().playLevelUpSound();
          debugPrint('🎉 自动修炼境界突破！当前境界: ${_player!.fullRealmName}');
          
          // 同步玩家数据到云端
          _syncPlayerDataToCloud();
          
          // 更新成就和任务进度（升级时）
          _achievementService?.checkAndUpdateAchievements(_player!);
          _taskService?.updateTaskProgress('level_reach', _player!.level);
        }
        
        // 定期更新修炼次数相关的成就和任务（每10次修炼更新一次，避免过于频繁）
        _cultivationCount++;
        if (_cultivationCount % 10 == 0) {
          _achievementService?.checkAndUpdateAchievements(_player!);
          _taskService?.addTaskProgress('cultivation_count', 10);
        }
        
        // 安全地调用notifyListeners
        _safeNotifyListeners();
        // debugPrint('自动修炼获得 $expGained 经验值'); // 已注释：减少日志输出
      } else {
        timer.cancel();
      }
    });
  }

  // 停止自动修炼
  void _stopAutoTraining() {
    _autoTrainingTimer?.cancel();
    _autoTrainingTimer = null;
  }

  // 开始游戏主循环
  void _startGameTick() {
    int tickCount = 0; // 添加计数器
    _gameTickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // 检查Provider是否还有监听器，避免在Widget销毁后调用notifyListeners
      if (!hasListeners) {
        timer.cancel();
        return;
      }
      
      if (_player != null) {
        tickCount++;
        
        // 检查并重置计数器
        _checkAndResetDailyCounters();
        _checkAndResetWeeklyCounters();
        
        // 更新在线时长（秒）
        _onlineTimeSeconds++;
        
        // 每60秒更新一次在线分钟数
        if (_onlineTimeSeconds % 60 == 0) {
          final onlineMinutes = _onlineTimeSeconds ~/ 60;
          _todayOnlineMinutes++;
          _weekOnlineMinutes++;
          
          // 更新任务进度
          _taskService?.updateTaskProgress('online_time', onlineMinutes);
          _taskService?.updateTaskProgress('online_today', _todayOnlineMinutes);
          _taskService?.updateTaskProgress('online_week', _weekOnlineMinutes);
        }
        
        // 检查是否在战斗中，如果在战斗中则暂停自动回复
        final isInBattle = _battleService?.isInBattle ?? false;
        bool needsUpdate = false;
        
        if (!isInBattle) {
          // 只在非战斗状态下自动恢复少量生命值和法力值（包含装备加成）
          final totalMaxHealth = _player!.actualMaxHealth + equipmentHealthBonus;
          final totalMaxMana = _player!.actualMaxMana + equipmentManaBonus;
          
          // 添加安全检查，防止异常大的数值
          final safeMaxHealth = totalMaxHealth.clamp(1, 1000000); // 限制最大生命值范围
          final safeMaxMana = totalMaxMana.clamp(1, 1000000); // 限制最大法力值范围
          
          if (_player!.currentHealth < safeMaxHealth) {
            final healthRestore = safeMaxHealth * 0.005; // 每秒恢复0.5%最大生命值
            final oldHealth = _player!.currentHealth;
            _player!.currentHealth = (_player!.currentHealth + healthRestore).clamp(0.0, safeMaxHealth).toDouble();
            needsUpdate = true;
            // 只在生命值显著变化时输出调试信息（每100点输出一次）
            if ((_player!.currentHealth - oldHealth) > 0 && (_player!.currentHealth.toInt() % 100 == 0 || _player!.currentHealth >= safeMaxHealth)) {
              debugPrint('🩸 自动回复生命值: ${_player!.currentHealth.toStringAsFixed(1)}/${safeMaxHealth.toStringAsFixed(1)}');
            }
          }
          if (_player!.currentMana < safeMaxMana) {
            final manaRestore = safeMaxMana * 0.01; // 每秒恢复1%最大法力值
            final oldMana = _player!.currentMana;
            _player!.currentMana = (_player!.currentMana + manaRestore).clamp(0.0, safeMaxMana).toDouble();
            needsUpdate = true;
            // 只在法力值显著变化时输出调试信息（每50点输出一次）
            if ((_player!.currentMana - oldMana) > 0 && (_player!.currentMana.toInt() % 50 == 0 || _player!.currentMana >= safeMaxMana)) {
              debugPrint('💙 自动回复法力值: ${_player!.currentMana.toStringAsFixed(1)}/${safeMaxMana.toStringAsFixed(1)}');
            }
          }
        } else {
          // 战斗中暂停自动回复，但仍然通知UI更新以显示战斗中的生命值变化
          needsUpdate = true;
          if (tickCount % 5 == 0) { // 每5秒输出一次，避免日志过多
            debugPrint('⚔️ 战斗中，暂停自动回复 - 当前生命值: ${_player!.currentHealth}/${_player!.actualMaxHealth}');
          }
        }
        
        // 只在有变化时才通知监听者
        if (needsUpdate) {
          _safeNotifyListeners();
          
          // 每2秒保存一次数据，确保生命值和法力值的变化被持久化
          if (tickCount % 2 == 0) {
            // 异步保存，避免阻塞UI
            _saveGameData().catchError((error) {
              debugPrint('💾 保存数据失败: $error');
            });
            // 减少日志输出频率，每10秒输出一次
            if (tickCount % 30 == 0) {
              debugPrint('💾 自动保存游戏数据 (生命值: ${_player!.currentHealth.toStringAsFixed(1)}, 法力值: ${_player!.currentMana.toStringAsFixed(1)})');
            }
          }
        }
      }
    });
  }

  // 计算离线收益
  void _calculateOfflineRewards() {
    if (_player == null || _player!.lastTrainingTime == null) return;
    
    final now = DateTime.now();
    final offlineTime = now.difference(_player!.lastTrainingTime!);
    
    if (offlineTime.inMinutes > 5 && _player!.isAutoTraining) {
      // 离线超过5分钟且开启了自动修炼，给予离线收益
      final offlineMinutes = offlineTime.inMinutes.clamp(0, 480); // 最多8小时离线收益
      final offlineTrainings = (offlineMinutes / 2).floor(); // 每2分钟一次修炼
      
      if (offlineTrainings > 0) {
        int totalExpGained = 0;
        for (int i = 0; i < offlineTrainings; i++) {
          totalExpGained += _player!.trainOnce();
        }
        
        debugPrint('离线修炼 $offlineMinutes 分钟，获得 $totalExpGained 经验值');
      }
    }
    
    _player!.lastTrainingTime = now;
  }

  // 保存游戏数据
  Future<void> saveGameData() async {
    await _saveGameData();
  }

  // 私有保存方法
  Future<void> _saveGameData() async {
    if (_player == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final playerJson = jsonEncode(_player!.toJson());
    await prefs.setString('player_data', playerJson);
    
    // 保存装备数据
    final equipmentJson = jsonEncode(_globalInventory.map((e) => e.toJson()).toList());
    await prefs.setString('equipment_data', equipmentJson);
    
    // 保存装备栏数据
    final equippedJson = jsonEncode(_equippedItems.map((e) => e?.toJson()).toList());
    await prefs.setString('equipped_data', equippedJson);
    
    // 保存道具背包数据
    final itemsJson = jsonEncode(_itemInventory);
    await prefs.setString('items_data', itemsJson);
  }

  // 加载游戏数据
  Future<void> _loadGameData() async {
    final prefs = await SharedPreferences.getInstance();
    final playerJson = prefs.getString('player_data');
    
    if (playerJson != null) {
      try {
        final playerData = jsonDecode(playerJson);
        _player = Player.fromJson(playerData);
        
        // 从SharedPreferences恢复玩家名字（确保使用注册时的名字）
        final savedName = prefs.getString('player_name');
        if (savedName != null && savedName.isNotEmpty) {
          _player = Player(
            name: savedName,  // 使用保存的名字
            level: _player!.level,
            currentExp: _player!.currentExp,
            totalExp: _player!.totalExp,
            spiritStones: _player!.spiritStones,
          );
          debugPrint('✅ 恢复玩家名字: $savedName');
        }
        
        // 加载装备数据
        final equipmentJson = prefs.getString('equipment_data');
        if (equipmentJson != null) {
          final equipmentList = jsonDecode(equipmentJson) as List;
          _globalInventory = equipmentList.map((e) => EquipmentItem.fromJson(e)).toList();
        } else {
          _globalInventory = [];
        }
        
        // 加载装备栏数据
        final equippedJson = prefs.getString('equipped_data');
        if (equippedJson != null) {
          final equippedList = jsonDecode(equippedJson) as List;
          final loadedItems = equippedList.map((e) => e != null ? EquipmentItem.fromJson(e) : null).toList();
          
          // 确保装备栏长度为8，如果不足则补null
          _equippedItems = List.filled(8, null);
          for (int i = 0; i < loadedItems.length && i < 8; i++) {
            _equippedItems[i] = loadedItems[i];
          }
        } else {
          _equippedItems = List.filled(8, null);
        }
        
        // 加载道具背包数据
        final itemsJson = prefs.getString('items_data');
        if (itemsJson != null) {
          final itemsData = jsonDecode(itemsJson) as Map<String, dynamic>;
          _itemInventory = itemsData.map((key, value) => MapEntry(key, value as int));
        } else {
          _itemInventory = {};
        }
        
        _calculateOfflineRewards();
        
        // 清理异常装备数据
        cleanupEquipmentData();
        
        // 如果之前开启了自动修炼，重新开始
        if (_player!.isAutoTraining) {
          _startAutoTraining();
        }
        
        notifyListeners();
      } catch (e) {
        debugPrint('加载游戏数据失败: $e');
        // 如果加载失败，尝试从保存的名字创建玩家
        final savedName = prefs.getString('player_name');
        if (savedName != null && savedName.isNotEmpty) {
          debugPrint('⚠️ 使用保存的名字创建玩家: $savedName');
          await createNewPlayer(savedName);
        } else {
          await createNewPlayer('修仙者');
        }
      }
    } else {
      // 如果没有保存的数据，检查是否有保存的名字
      final savedName = prefs.getString('player_name');
      if (savedName != null && savedName.isNotEmpty) {
        debugPrint('⚠️ 没有游戏数据，使用保存的名字: $savedName');
        await createNewPlayer(savedName);
      } else {
        await createNewPlayer('修仙者');
      }
    }
  }

  // 同步玩家数据到云端（私有方法）
  Future<void> _syncPlayerDataToCloud() async {
    await syncPlayerDataToCloud();
  }
  
  // 同步玩家数据到云端（公共方法，可以手动调用）
  Future<void> syncPlayerDataToCloud() async {
    if (_player == null) return;
    
    try {
      final apiService = ApiService();
      final playerId = await apiService.getCloudPlayerId();
      
      if (playerId == null) {
        debugPrint('⚠️ 未获取到玩家ID，跳过同步');
        return;
      }
      
      // 先尝试同步离线队列
      await _syncOfflineQueue(playerId, apiService);
      
      // 批量更新所有玩家数据
      final updates = {
        // 玩家基础数据
        'name': _player!.name,
        'level': _player!.level,
        'currentLayer': _player!.currentLayer,  // 保存当前层数
        'currentExp': _player!.currentExp,
        'totalExp': _player!.totalExp,
        'spiritStones': _player!.spiritStones,
        'currentHealth': _player!.currentHealth,
        'currentMana': _player!.currentMana,
        'cultivationPoints': _player!.cultivationPoints,
        'power': _player!.totalPower,
        
        // 装备和道具数据
        'equipment': _globalInventory.map((e) => e.toJson()).toList(),
        'equipped': _equippedItems.map((e) => e?.toJson()).toList(),
        'items': _itemInventory,
        
        // 功法数据
        'learnedTechniques': _player!.learnedTechniques.map((t) => t.toJson()).toList(),
        
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      final success = await apiService.batchUpdatePlayer(playerId, updates);
      
      if (success) {
        debugPrint('☁️ 玩家数据已批量同步到云端: ${_player!.name}, 等级: ${_player!.level}, 战力: ${_player!.totalPower}');
        debugPrint('   📦 装备背包: ${_globalInventory.length} 件, 装备栏: ${_equippedItems.where((e) => e != null).length} 件, 道具: ${_itemInventory.length} 种');
        debugPrint('   📚 功法: ${_player!.learnedTechniques.length} 个');
      } else {
        // 同步失败，添加到离线队列
        _addToOfflineQueue(updates);
        debugPrint('⚠️ 批量同步失败，已添加到离线队列');
      }
    } catch (e) {
      // 网络异常，添加到离线队列
      final updates = {
        // 玩家基础数据
        'name': _player!.name,
        'level': _player!.level,
        'currentLayer': _player!.currentLayer,  // 保存当前层数
        'currentExp': _player!.currentExp,
        'totalExp': _player!.totalExp,
        'spiritStones': _player!.spiritStones,
        'currentHealth': _player!.currentHealth,
        'currentMana': _player!.currentMana,
        'cultivationPoints': _player!.cultivationPoints,
        'power': _player!.totalPower,
        
        // 装备和道具数据
        'equipment': _globalInventory.map((e) => e.toJson()).toList(),
        'equipped': _equippedItems.map((e) => e?.toJson()).toList(),
        'items': _itemInventory,
        
        // 功法数据
        'learnedTechniques': _player!.learnedTechniques.map((t) => t.toJson()).toList(),
        
        'timestamp': DateTime.now().toIso8601String(),
      };
      _addToOfflineQueue(updates);
      debugPrint('❌ 网络异常，已添加到离线队列: $e');
    }
  }

  /// 添加更新到离线队列
  void _addToOfflineQueue(Map<String, dynamic> updates) {
    _offlineQueue.add(updates);
    // 限制队列大小，最多保留最近100次更新
    if (_offlineQueue.length > 100) {
      _offlineQueue.removeAt(0);
    }
    _saveOfflineQueue();
    debugPrint('📥 离线队列: ${_offlineQueue.length} 条待同步');
  }

  /// 同步离线队列
  Future<void> _syncOfflineQueue(String playerId, ApiService apiService) async {
    if (_offlineQueue.isEmpty) return;

    debugPrint('🔄 开始同步离线队列: ${_offlineQueue.length} 条记录');
    
    int successCount = 0;
    final failedUpdates = <Map<String, dynamic>>[];

    for (final updates in _offlineQueue) {
      try {
        final success = await apiService.batchUpdatePlayer(playerId, updates);
        if (success) {
          successCount++;
        } else {
          failedUpdates.add(updates);
        }
      } catch (e) {
        failedUpdates.add(updates);
        debugPrint('❌ 同步离线数据失败: $e');
      }
    }

    // 更新队列，只保留失败的
    _offlineQueue = failedUpdates;
    _saveOfflineQueue();

    if (successCount > 0) {
      debugPrint('✅ 离线队列同步完成: 成功 $successCount 条, 失败 ${failedUpdates.length} 条');
    }
  }

  /// 保存离线队列到本地
  Future<void> _saveOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queueJson = jsonEncode(_offlineQueue);
      await prefs.setString('offline_queue', queueJson);
    } catch (e) {
      debugPrint('❌ 保存离线队列失败: $e');
    }
  }

  /// 加载离线队列
  Future<void> _loadOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queueJson = prefs.getString('offline_queue');
      if (queueJson != null) {
        final queueList = jsonDecode(queueJson) as List;
        _offlineQueue = queueList.map((e) => Map<String, dynamic>.from(e)).toList();
        debugPrint('📥 加载离线队列: ${_offlineQueue.length} 条记录');
      }
    } catch (e) {
      debugPrint('❌ 加载离线队列失败: $e');
    }
  }

  // 重置游戏数据
  Future<void> resetGame() async {
    _stopAutoTraining();
    _player = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('player_data');
    await prefs.remove('equipment_data');
    await prefs.remove('equipped_data');
    
    _globalInventory.clear();
    _equippedItems = List.filled(8, null);
    
    notifyListeners();
  }

  // 登出账号
  Future<void> logout() async {
    debugPrint('🚪 开始登出流程...');
    
    // 停止所有定时器
    _stopAutoTraining();
    _gameTickTimer?.cancel();
    _cloudSyncTimer?.cancel();
    
    // 停止成就和任务的自动同步
    _achievementService?.stopAutoSync();
    _taskService?.stopAutoSync();
    
    // 清空玩家数据
    _player = null;
    _globalInventory.clear();
    _equippedItems = List.filled(8, null);
    _itemInventory.clear();
    _offlineQueue.clear();
    
    // 清空本地存储
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('player_data');
    await prefs.remove('equipment_data');
    await prefs.remove('equipped_data');
    await prefs.remove('cloud_player_id');
    await prefs.remove('player_name');
    await prefs.remove('offline_queue');
    
    debugPrint('✅ 登出成功，已清空所有数据');
    notifyListeners();
  }

  // 添加装备到全局背包
  void addEquipmentToInventory(EquipmentItem equipment) {
    _globalInventory.add(equipment);
    debugPrint('📦 装备添加成功: ${equipment.name}');
    _markPlayerDataChanged(); // 标记数据已变化，触发云端同步
    _saveGameData();
    notifyListeners();
  }

  // 从全局背包移除装备
  void removeEquipmentFromInventory(EquipmentItem equipment) {
    _globalInventory.remove(equipment);
    _saveGameData();
    notifyListeners();
  }

  // 从商店购买装备
  void purchaseEquipmentFromShop(String itemName, String description, int itemId, Map<String, dynamic>? shopData) {
    // 检查并重置计数器
    _checkAndResetDailyCounters();
    _checkAndResetWeeklyCounters();
    
    final equipment = EquipmentItem.fromShopData(itemName, description, itemId, shopData);
    addEquipmentToInventory(equipment);
    debugPrint('🎒 装备已添加到背包: ${equipment.name}, 攻击+${equipment.attackBonus}, 防御+${equipment.defenseBonus}');
    debugPrint('🎒 当前背包装备数量: ${_globalInventory.length}');
    
    // 更新购买计数
    if (_player != null) {
      _player!.shopPurchaseCount++;
      _dailyShopPurchases++;
      _weeklyShopPurchases++;
      
      // 更新成就和任务进度
      _achievementService?.checkAndUpdateAchievements(_player!);
      _taskService?.updateTaskProgress('shop_purchase', _player!.shopPurchaseCount);
      _taskService?.updateTaskProgress('shop_purchase_today', _dailyShopPurchases);
      _taskService?.updateTaskProgress('shop_purchase_week', _weeklyShopPurchases);
    }
    
    notifyListeners();
  }

  // 从商店购买道具
  void purchaseItemFromShop(String itemName, int quantity) {
    // 检查并重置计数器
    _checkAndResetDailyCounters();
    _checkAndResetWeeklyCounters();
    
    final oldCount = _itemInventory[itemName] ?? 0;
    addItemToInventory(itemName, quantity);
    final newCount = _itemInventory[itemName] ?? 0;
    debugPrint('🎒 道具购买: $itemName 数量从 $oldCount 增加到 $newCount (添加了 $quantity 个)');
    debugPrint('🎒 当前道具背包: $_itemInventory');
    
    // 更新购买计数
    if (_player != null) {
      _player!.shopPurchaseCount++;
      _dailyShopPurchases++;
      _weeklyShopPurchases++;
      
      // 更新任务进度
      _taskService?.updateTaskProgress('shop_purchase', _player!.shopPurchaseCount);
      _taskService?.updateTaskProgress('shop_purchase_today', _dailyShopPurchases);
      _taskService?.updateTaskProgress('shop_purchase_week', _weeklyShopPurchases);
    }
    
    _markPlayerDataChanged(); // 标记数据已变化，触发云端同步
    notifyListeners();
  }

  // 添加道具到背包
  void addItemToInventory(String itemName, int quantity) {
    final oldCount = _itemInventory[itemName] ?? 0;
    _itemInventory[itemName] = oldCount + quantity;
    final newCount = _itemInventory[itemName] ?? 0;
    _markPlayerDataChanged(); // 标记数据已变化
    debugPrint('🎒 addItemToInventory: $itemName 从 $oldCount 增加 $quantity 到 $newCount');
    _saveGameData();
    debugPrint('🎒 数据已保存，当前背包: $_itemInventory');
  }

  // 使用道具
    // 使用道具
  bool useItem(String itemName) {
    if ((_itemInventory[itemName] ?? 0) <= 0) {
      return false;
    }

    if (_player == null) return false;

    // 检查并重置计数器
    _checkAndResetDailyCounters();
    _checkAndResetWeeklyCounters();

    bool used = false;
    bool isPotionUse = false; // 是否是丹药使用（不是材料消耗）
    
    switch (itemName) {
      case '疗伤丹':
        final healAmount = 100.0;
        final oldHealth = _player!.currentHealth;
        _player!.currentHealth = (_player!.currentHealth + healAmount).clamp(0.0, _player!.actualMaxHealth + equipmentHealthBonus);
        debugPrint('💊 使用疗伤丹: ${oldHealth.toInt()} -> ${_player!.currentHealth.toInt()}');
        used = true;
        isPotionUse = true;
        break;
      case '回灵丹':
        final manaAmount = 80.0;
        final oldMana = _player!.currentMana;
        _player!.currentMana = (_player!.currentMana + manaAmount).clamp(0.0, _player!.actualMaxMana + equipmentManaBonus);
        debugPrint('💊 使用回灵丹: ${oldMana.toInt()} -> ${_player!.currentMana.toInt()}');
        used = true;
        isPotionUse = true;
        break;
      case '经验丹':
        final expAmount = 50;
        _player!.currentExp += expAmount;
        _player!.totalExp += expAmount;
        _markPlayerDataChanged();
        debugPrint('💊 使用经验丹: +$expAmount 经验');
        // 检查升级
        while (_player!.currentExp >= _player!.currentRealm.maxExp) {
          _player!.levelUp();
          debugPrint('🎉 升级到 ${_player!.level} 级！');
        }
        used = true;
        isPotionUse = true;
        break;
      // 制作材料 - 只消耗不产生效果，不算丹药使用
      case '灵草':
      case '血莲':
      case '蓝晶':
      case '铁矿':
      case '钢材':
      case '魔晶':
        debugPrint('🔨 消耗制作材料: $itemName（不计入丹药使用）');
        used = true;
        isPotionUse = false; // 材料消耗不算丹药使用
        break;
    }

    if (used) {
      _itemInventory[itemName] = _itemInventory[itemName]! - 1;
      if (_itemInventory[itemName]! <= 0) {
        _itemInventory.remove(itemName);
      }
      
      // 只有丹药使用才更新计数和任务进度
      if (isPotionUse) {
        // 更新道具使用计数
        _player!.itemUseCount++;
        _dailyItemUses++;
        _weeklyItemUses++;
        
        debugPrint('💊 丹药使用追踪: 累计${_player!.itemUseCount}次, 今日${_dailyItemUses}次, 本周${_weeklyItemUses}次');
        
        // 更新成就进度
        _achievementService?.checkAndUpdateAchievements(_player!);
        
        // 更新任务进度
        _taskService?.updateTaskProgress('item_use', _player!.itemUseCount);
        _taskService?.updateTaskProgress('item_use_today', _dailyItemUses);
        _taskService?.updateTaskProgress('item_use_week', _weeklyItemUses);
      }
      
      _saveGameData();
      notifyListeners();
    }

    return used;
  }
  // 获取道具数量
  int getItemCount(String itemName) {
    return _itemInventory[itemName] ?? 0;
  }

  // 装备物品到指定槽位
  void equipItem(EquipmentItem item, int slotIndex) {
    if (slotIndex < 0 || slotIndex >= 8) return;
    
    // 如果槽位已有装备，先卸载到背包
    if (_equippedItems[slotIndex] != null) {
      final oldItem = _equippedItems[slotIndex]!;
      addEquipmentToInventory(oldItem);
    }
    
    // 装备新物品
    _equippedItems[slotIndex] = item;
    removeEquipmentFromInventory(item);
    
    debugPrint('⚔️ 装备成功: ${item.name} -> 槽位 ${slotIndex + 1}');
    
    // 更新成就和任务进度
    if (_player != null) {
      _achievementService?.checkAndUpdateAchievements(_player!);
      _taskService?.updateTaskProgress('weapon_equipped', _equippedItems.where((item) => item != null).length);
    }
    
    _saveGameData();
    notifyListeners();
  }

  // 卸载指定槽位的装备
  void unequipItem(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= 8) return;
    
    final unequippedItem = _equippedItems[slotIndex];
    if (unequippedItem != null) {
      _equippedItems[slotIndex] = null;
      addEquipmentToInventory(unequippedItem);
      
      // 卸载装备后，调整当前生命值和法力值，确保不超过新的最大值
      _adjustHealthAndManaAfterUnequip();
      
      debugPrint('🎒 卸载装备: ${unequippedItem.name}');
      _saveGameData();
      notifyListeners();
    }
  }
  
  // 卸载装备后调整生命值和法力值
  void _adjustHealthAndManaAfterUnequip() {
    if (_player == null) return;
    
    final newMaxHealth = _player!.actualMaxHealth + equipmentHealthBonus;
    final newMaxMana = _player!.actualMaxMana + equipmentManaBonus;
    
    // 如果当前生命值超过新的最大值，调整为新的最大值
    if (_player!.currentHealth > newMaxHealth) {
      _player!.currentHealth = newMaxHealth;
      debugPrint('🩸 调整生命值: ${_player!.currentHealth}/${newMaxHealth}');
    }
    
    // 如果当前法力值超过新的最大值，调整为新的最大值
    if (_player!.currentMana > newMaxMana) {
      _player!.currentMana = newMaxMana;
      debugPrint('💙 调整法力值: ${_player!.currentMana}/${newMaxMana}');
    }
  }

  // 计算装备攻击加成
  double get equipmentAttackBonus {
    final bonus = _equippedItems
        .where((item) => item != null)
        .fold(0.0, (sum, item) => sum + item!.attackBonus);
    
    // 添加调试日志
    if (bonus > 1000) {
      debugPrint('⚠️ 装备攻击加成异常: $bonus');
      for (int i = 0; i < _equippedItems.length; i++) {
        final item = _equippedItems[i];
        if (item != null) {
          debugPrint('  槽位$i: ${item.name} - 攻击加成: ${item.attackBonus}');
        }
      }
    }
    
    // 限制装备加成范围，防止异常值
    return bonus.clamp(0, 10000);
  }

  // 计算装备防御加成
  double get equipmentDefenseBonus {
    final bonus = _equippedItems
        .where((item) => item != null)
        .fold(0.0, (sum, item) => sum + item!.defenseBonus);
    
    // 添加调试日志
    if (bonus > 1000) {
      debugPrint('⚠️ 装备防御加成异常: $bonus');
      for (int i = 0; i < _equippedItems.length; i++) {
        final item = _equippedItems[i];
        if (item != null) {
          debugPrint('  槽位$i: ${item.name} - 防御加成: ${item.defenseBonus}');
        }
      }
    }
    
    // 限制装备加成范围，防止异常值
    return bonus.clamp(0, 10000);
  }

  // 计算装备生命加成
  double get equipmentHealthBonus {
    final bonus = _equippedItems
        .where((item) => item != null)
        .fold(0.0, (sum, item) => sum + item!.healthBonus);
    // 限制装备加成范围，防止异常值
    return bonus.clamp(0, 100000);
  }

  // 计算装备法力加成
  double get equipmentManaBonus {
    final bonus = _equippedItems
        .where((item) => item != null)
        .fold(0.0, (sum, item) => sum + item!.manaBonus);
    // 限制装备加成范围，防止异常值
    return bonus.clamp(0, 50000);
  }

  // 玩家受伤处理
  void playerTakeDamage(double damage) {
    if (_player == null) return;
    
    final actualDamage = damage.clamp(1.0, damage);
    _player!.currentHealth = (_player!.currentHealth - actualDamage)
        .clamp(0.0, _player!.actualMaxHealth + equipmentHealthBonus);
    
    // debugPrint('💔 玩家受到 ${actualDamage.toStringAsFixed(1)} 点伤害，剩余血量: ${_player!.currentHealth.toStringAsFixed(1)}'); // 已注释：减少日志输出
    
    // 检查死亡
    if (_player!.currentHealth <= 0) {
      debugPrint('💀 玩家死亡！');
      // 这里可以添加死亡处理逻辑
    }
    
    notifyListeners();
  }

  // 清理异常装备数据
  void cleanupEquipmentData() {
    bool hasChanges = false;
    
    // 清理装备栏中的异常数据
    for (int i = 0; i < _equippedItems.length; i++) {
      final item = _equippedItems[i];
      if (item != null) {
        if (item.attackBonus > 10000 || item.defenseBonus > 10000 || 
            item.healthBonus > 100000 || item.manaBonus > 100000) {
          debugPrint('🧹 清理异常装备: ${item.name} - 攻击:${item.attackBonus}, 防御:${item.defenseBonus}');
          _equippedItems[i] = null;
          hasChanges = true;
        }
      }
    }
    
    // 清理背包中的异常数据
    _globalInventory.removeWhere((item) {
      if (item.attackBonus > 10000 || item.defenseBonus > 10000 || 
          item.healthBonus > 100000 || item.manaBonus > 100000) {
        debugPrint('🧹 清理异常装备: ${item.name} - 攻击:${item.attackBonus}, 防御:${item.defenseBonus}');
        return true;
      }
      return false;
    });
    
    if (hasChanges) {
      _saveGameData();
      notifyListeners();
      debugPrint('🧹 装备数据清理完成');
    }
  }

  // 安全的notifyListeners包装方法
  void _safeNotifyListeners() {
    if (hasListeners) {
      try {
        notifyListeners();
      } catch (e) {
        debugPrint('⚠️ notifyListeners错误: $e');
      }
    }
  }

  // 测试方法：添加制作材料
  void addTestMaterials() {
    // 丹药制作材料
    addItemToInventory('灵草', 10);
    addItemToInventory('血莲', 8);
    addItemToInventory('蓝晶', 6);
    
    // 武器制作材料
    addItemToInventory('铁矿', 15);
    addItemToInventory('钢材', 12);
    addItemToInventory('魔晶', 5);
    
    // 额外灵石用于制作
    _player!.spiritStones += 500;
    
    debugPrint('🎁 已添加测试材料：');
    debugPrint('   灵草 x10, 血莲 x8, 蓝晶 x6');
    debugPrint('   铁矿 x15, 钢材 x12, 魔晶 x5');
    debugPrint('   灵石 +500');
    
    _saveGameData();
    notifyListeners();
  }

  // ==================== 云端智能同步功能 ====================

  /// 标记玩家数据已变化
  void _markPlayerDataChanged() {
    _playerDataChanged = true;
  }

  /// 启动云端智能同步（每30秒检查，只在数据变化时同步）
  void startCloudAutoSync() async {
    // 立即同步一次
    _syncIfNeeded();

    // 启动定时同步
    _cloudSyncTimer?.cancel();
    _cloudSyncTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _syncIfNeeded();
    });
    
    debugPrint(' 云端智能同步已启动（每30秒检查）');
    
    // 启动成就和任务的自动同步
    final apiService = ApiService();
    final playerId = await apiService.getCloudPlayerId();
    if (playerId != null) {
      // 启动成就自动同步
      if (_achievementService != null) {
        _achievementService!.startAutoSync(playerId);
        debugPrint(' 成就自动同步已启动');
      }
      
      // 启动任务自动同步
      if (_taskService != null) {
        _taskService!.startAutoSync(playerId);
        debugPrint(' 任务自动同步已启动');
      }
    }
  }

  /// 智能同步：只在数据变化时同步
  void _syncIfNeeded() {
    if (_playerDataChanged) {
      syncPlayerDataToCloud();
      _playerDataChanged = false;
      debugPrint('✅ 检测到数据变化，已同步到云端');
    } else {
      debugPrint('⏭️ 数据未变化，跳过本次同步');
    }
  }

  /// 停止云端自动同步
  void stopCloudAutoSync() {
    _cloudSyncTimer?.cancel();
    _cloudSyncTimer = null;
    debugPrint('⏹️ 云端智能同步已停止');
  }

  @override
  void dispose() {
    // 在销毁前保存最新的游戏数据
    _saveGameData();
    // 停止云端同步
    stopCloudAutoSync();
    // 重置在线时长（退出游戏时清零）
    _onlineTimeSeconds = 0;
    _autoTrainingTimer?.cancel();
    _gameTickTimer?.cancel();
    super.dispose();
  }
}
