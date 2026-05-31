import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/player.dart';
import 'audio_service.dart';
import 'ai_task_generator.dart';
import 'api_service.dart';
import 'dart:async';

class TaskService extends ChangeNotifier {
  List<Task> _allTasks = [];
  List<PlayerTask> _playerTasks = [];
  List<String> _newlyCompletedTasks = [];
  final ApiService _apiService = ApiService();
  Timer? _syncTimer;

  List<Task> get allTasks => _allTasks;
  List<PlayerTask> get playerTasks => _playerTasks;
  List<String> get newlyCompletedTasks => _newlyCompletedTasks;

  // 获取可用任务（已解锁且未完成）
  List<Task> get availableTasks {
    return _allTasks.where((task) {
      final playerTask = getPlayerTask(task.id);
      if (playerTask == null) return _canUnlockTask(task);
      return playerTask.status == TaskStatus.active && !playerTask.isExpired(task);
    }).toList();
  }

  // 获取已完成任务
  List<Task> get completedTasks {
    return _allTasks.where((task) {
      final playerTask = getPlayerTask(task.id);
      return playerTask?.status == TaskStatus.completed;
    }).toList();
  }

  // 获取可领取奖励的任务
  List<Task> get claimableTasks {
    return completedTasks.where((task) {
      final playerTask = getPlayerTask(task.id);
      return playerTask?.status == TaskStatus.completed;
    }).toList();
  }

  // 初始化任务系统
  Future<void> initializeTasks() async {
    try {
      debugPrint('🎯 开始初始化任务系统...');
      _initializeTaskTemplates();
      // 先尝试从云端加载
      await _loadPlayerTasksFromCloud();
      // 如果云端没有数据，再从本地加载
      if (_playerTasks.isEmpty) {
        await _loadPlayerTasks();
      }
      // 如果还是空的（新玩家），激活初始任务
      if (_playerTasks.isEmpty) {
        _activateInitialTasks();
      }
      _refreshDailyTasks();
      _refreshWeeklyTasks();
      debugPrint('🎯 任务系统初始化完成，共 ${_allTasks.length} 个任务模板，${_playerTasks.length} 个激活任务');
    } catch (e) {
      debugPrint('🎯 任务系统初始化失败: $e');
    }
  }

  // 从云端加载任务数据
  Future<void> _loadPlayerTasksFromCloud() async {
    try {
      final playerId = await _apiService.getCloudPlayerId();
      if (playerId == null) {
        debugPrint('⚠️ 未获取到玩家ID，将使用本地数据初始化任务');
        return;
      }

      final data = await _apiService.getPlayerTasks(playerId);
      if (data != null && data['tasks'] != null) {
        final tasksList = data['tasks'] as List;
        _playerTasks = tasksList.map((json) => PlayerTask.fromJson(json)).toList();
        // 同步到本地
        await _savePlayerTasks();
        debugPrint('☁️ 从云端加载任务成功: ${_playerTasks.length} 个任务');
      } else {
        debugPrint('☁️ 云端暂无任务数据，将创建默认任务');
      }
    } catch (e) {
      debugPrint('❌ 从云端加载任务失败: $e，将使用本地数据');
    }
  }

  // 初始化任务模板
  void _initializeTaskTemplates() {
    _allTasks = _getTaskTemplates();
  }

  // 获取所有任务模板
  List<Task> _getTaskTemplates() {
    return [
      // ========== 主线任务（新手引导）==========
      Task(
        id: 'main_first_cultivation',
        name: 'Path of Cultivation',
        description: 'Perform your first cultivation',
        type: TaskType.main,
        priority: 1,
        conditions: [TaskCondition(type: 'cultivation_count', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 100), TaskReward(type: RewardType.experience, amount: 50)],
      ),
      Task(
        id: 'main_reach_level_1',
        name: 'First Glimpse',
        description: 'Reach Qi Refining realm',
        type: TaskType.main,
        priority: 2,
        conditions: [TaskCondition(type: 'level_reach', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 200), TaskReward(type: RewardType.experience, amount: 100)],
        prerequisites: ['main_first_cultivation'],
      ),
      Task(
        id: 'main_learn_technique',
        name: 'Technique Novice',
        description: 'Learn your first technique',
        type: TaskType.main,
        priority: 3,
        conditions: [TaskCondition(type: 'technique_count', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 300), TaskReward(type: RewardType.experience, amount: 150)],
        prerequisites: ['main_reach_level_1'],
      ),
      Task(
        id: 'main_first_purchase',
        name: 'First Trade',
        description: 'Buy your first item from the shop',
        type: TaskType.main,
        priority: 4,
        conditions: [TaskCondition(type: 'shop_purchase', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 200), TaskReward(type: RewardType.experience, amount: 100)],
        prerequisites: ['main_learn_technique'],
      ),
      Task(
        id: 'main_use_item',
        name: 'Pill Usage',
        description: 'Use an item once',
        type: TaskType.main,
        priority: 5,
        conditions: [TaskCondition(type: 'item_use', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 250), TaskReward(type: RewardType.experience, amount: 120)],
        prerequisites: ['main_first_purchase'],
      ),
      Task(
        id: 'main_reach_level_2',
        name: 'Path to Foundation',
        description: 'Reach Foundation Establishment realm',
        type: TaskType.main,
        priority: 6,
        conditions: [TaskCondition(type: 'level_reach', targetValue: 2)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 500), TaskReward(type: RewardType.experience, amount: 300)],
        prerequisites: ['main_use_item'],
      ),
      Task(
        id: 'main_layer_5',
        name: 'Layer Breakthrough',
        description: 'Reach layer 5 of any realm',
        type: TaskType.main,
        priority: 7,
        conditions: [TaskCondition(type: 'layer_reach', targetValue: 5)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 800), TaskReward(type: RewardType.experience, amount: 500)],
        prerequisites: ['main_reach_level_2'],
      ),
      Task(
        id: 'main_reach_level_3',
        name: 'Golden Core Path',
        description: 'Reach Golden Core realm',
        type: TaskType.main,
        priority: 8,
        conditions: [TaskCondition(type: 'level_reach', targetValue: 3)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000), TaskReward(type: RewardType.experience, amount: 1000)],
        prerequisites: ['main_layer_5'],
      ),
      Task(
        id: 'main_technique_3',
        name: 'Technique Mastery',
        description: 'Learn 3 different techniques',
        type: TaskType.main,
        priority: 9,
        conditions: [TaskCondition(type: 'technique_count', targetValue: 3)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 3000), TaskReward(type: RewardType.experience, amount: 1500)],
        prerequisites: ['main_reach_level_3'],
      ),
      Task(
        id: 'main_reach_level_4',
        name: 'Nascent Soul Realm',
        description: 'Reach Nascent Soul realm',
        type: TaskType.main,
        priority: 10,
        conditions: [TaskCondition(type: 'level_reach', targetValue: 4)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 5000), TaskReward(type: RewardType.experience, amount: 3000)],
        prerequisites: ['main_technique_3'],
      ),
      // ========== 日常任务 ==========
      Task(
        id: 'daily_cultivation_10',
        name: 'Daily Cultivation',
        description: 'Cultivate 10 times today',
        type: TaskType.daily,
        priority: 1,
        conditions: [TaskCondition(type: 'cultivation_today', targetValue: 10)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 100), TaskReward(type: RewardType.experience, amount: 50)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_cultivation_30',
        name: 'Diligent Practice',
        description: 'Cultivate 30 times today',
        type: TaskType.daily,
        priority: 2,
        conditions: [TaskCondition(type: 'cultivation_today', targetValue: 30)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 300), TaskReward(type: RewardType.experience, amount: 150)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_cultivation_50',
        name: 'Hard Training',
        description: 'Cultivate 50 times today',
        type: TaskType.daily,
        priority: 3,
        conditions: [TaskCondition(type: 'cultivation_today', targetValue: 50)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 500), TaskReward(type: RewardType.experience, amount: 300)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_shop_1',
        name: 'Daily Shopping',
        description: 'Buy from shop 1 time today',
        type: TaskType.daily,
        priority: 4,
        conditions: [TaskCondition(type: 'shop_purchase_today', targetValue: 1)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 80)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_shop_3',
        name: 'Resource Purchase',
        description: 'Buy from shop 3 times today',
        type: TaskType.daily,
        priority: 5,
        conditions: [TaskCondition(type: 'shop_purchase_today', targetValue: 3)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 200)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_item_use_3',
        name: 'Pill Consumption',
        description: 'Use items 3 times today',
        type: TaskType.daily,
        priority: 6,
        conditions: [TaskCondition(type: 'item_use_today', targetValue: 3)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 150)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_item_use_10',
        name: 'Pill Regimen',
        description: 'Use items 10 times today',
        type: TaskType.daily,
        priority: 7,
        conditions: [TaskCondition(type: 'item_use_today', targetValue: 10)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 400)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_online_10min',
        name: 'Daily Check-in',
        description: 'Stay online for 10 minutes today',
        type: TaskType.daily,
        priority: 8,
        conditions: [TaskCondition(type: 'online_today', targetValue: 10)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 100)],
        repeatable: true,
        timeLimit: 86400,
      ),
      Task(
        id: 'daily_online_30min',
        name: 'Focused Training',
        description: 'Stay online for 30 minutes today',
        type: TaskType.daily,
        priority: 9,
        conditions: [TaskCondition(type: 'online_today', targetValue: 30)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 300)],
        repeatable: true,
        timeLimit: 86400,
      ),
      // ========== 周常任务 ==========
      Task(
        id: 'weekly_cultivation_200',
        name: 'Weekly Cultivation',
        description: 'Cultivate 200 times this week',
        type: TaskType.weekly,
        priority: 1,
        conditions: [TaskCondition(type: 'cultivation_week', targetValue: 200)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 1000), TaskReward(type: RewardType.experience, amount: 500)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_cultivation_500',
        name: 'Cultivation Maniac',
        description: 'Cultivate 500 times this week',
        type: TaskType.weekly,
        priority: 2,
        conditions: [TaskCondition(type: 'cultivation_week', targetValue: 500)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 3000), TaskReward(type: RewardType.experience, amount: 1500)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_layers_5',
        name: 'Realm Breakthrough',
        description: 'Break through 5 layers this week',
        type: TaskType.weekly,
        priority: 3,
        conditions: [TaskCondition(type: 'layers_week', targetValue: 5)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000), TaskReward(type: RewardType.experience, amount: 1000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_layers_10',
        name: 'Cultivation Progress',
        description: 'Break through 10 layers this week',
        type: TaskType.weekly,
        priority: 4,
        conditions: [TaskCondition(type: 'layers_week', targetValue: 10)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 5000), TaskReward(type: RewardType.experience, amount: 3000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_technique_2',
        name: 'Technique Collection',
        description: 'Learn 2 new techniques this week',
        type: TaskType.weekly,
        priority: 5,
        conditions: [TaskCondition(type: 'technique_learn_week', targetValue: 2)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000), TaskReward(type: RewardType.experience, amount: 1000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_shop_20',
        name: 'Weekly Shopping',
        description: 'Buy from shop 20 times this week',
        type: TaskType.weekly,
        priority: 6,
        conditions: [TaskCondition(type: 'shop_purchase_week', targetValue: 20)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 1500)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_shop_50',
        name: 'Shopping Expert',
        description: 'Buy from shop 50 times this week',
        type: TaskType.weekly,
        priority: 7,
        conditions: [TaskCondition(type: 'shop_purchase_week', targetValue: 50)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 4000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_item_use_30',
        name: 'Weekly Pill Use',
        description: 'Use items 30 times this week',
        type: TaskType.weekly,
        priority: 8,
        conditions: [TaskCondition(type: 'item_use_week', targetValue: 30)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_online_5hour',
        name: 'Weekly Online',
        description: 'Stay online for 5 hours total this week',
        type: TaskType.weekly,
        priority: 9,
        conditions: [TaskCondition(type: 'online_week', targetValue: 300)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2500)],
        repeatable: true,
        timeLimit: 604800,
      ),
      Task(
        id: 'weekly_online_10hour',
        name: 'Extended Online',
        description: 'Stay online for 10 hours total this week',
        type: TaskType.weekly,
        priority: 10,
        conditions: [TaskCondition(type: 'online_week', targetValue: 600)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 5000)],
        repeatable: true,
        timeLimit: 604800,
      ),
      // ========== 成就任务 ==========
      Task(
        id: 'achievement_online_5min',
        name: 'Entering the World',
        description: 'Stay online for 5 minutes total',
        type: TaskType.achievement,
        priority: 1,
        conditions: [TaskCondition(type: 'online_time', targetValue: 5)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 100)],
      ),
      Task(
        id: 'achievement_online_15min',
        name: 'Small Achievement',
        description: 'Stay online for 15 minutes total',
        type: TaskType.achievement,
        priority: 2,
        conditions: [TaskCondition(type: 'online_time', targetValue: 15)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 300)],
        prerequisites: ['achievement_online_5min'],
      ),
      Task(
        id: 'achievement_online_30min',
        name: 'Diligent Online',
        description: 'Stay online for 30 minutes total',
        type: TaskType.achievement,
        priority: 3,
        conditions: [TaskCondition(type: 'online_time', targetValue: 30)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 500)],
        prerequisites: ['achievement_online_15min'],
      ),
      Task(
        id: 'achievement_online_1hour',
        name: 'Focused Mind',
        description: 'Stay online for 1 hour total',
        type: TaskType.achievement,
        priority: 4,
        conditions: [TaskCondition(type: 'online_time', targetValue: 60)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 1000)],
        prerequisites: ['achievement_online_30min'],
      ),
      Task(
        id: 'achievement_online_2hour',
        name: 'Obsessed',
        description: 'Stay online for 2 hours total',
        type: TaskType.achievement,
        priority: 5,
        conditions: [TaskCondition(type: 'online_time', targetValue: 120)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000)],
        prerequisites: ['achievement_online_1hour'],
      ),
      Task(
        id: 'achievement_online_4hour',
        name: 'Cultivation Fanatic',
        description: 'Stay online for 4 hours total',
        type: TaskType.achievement,
        priority: 6,
        conditions: [TaskCondition(type: 'online_time', targetValue: 240)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 4000)],
        prerequisites: ['achievement_online_2hour'],
      ),
      Task(
        id: 'achievement_cultivation_50',
        name: 'Cultivation Beginner',
        description: 'Cultivate 50 times total',
        type: TaskType.achievement,
        priority: 7,
        conditions: [TaskCondition(type: 'cultivation_count', targetValue: 50)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 200)],
      ),
      Task(
        id: 'achievement_cultivation_200',
        name: 'Cultivation Success',
        description: 'Cultivate 200 times total',
        type: TaskType.achievement,
        priority: 8,
        conditions: [TaskCondition(type: 'cultivation_count', targetValue: 200)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 1000)],
        prerequisites: ['achievement_cultivation_50'],
      ),
      Task(
        id: 'achievement_cultivation_1000',
        name: 'Cultivation Master',
        description: 'Cultivate 1000 times total',
        type: TaskType.achievement,
        priority: 9,
        conditions: [TaskCondition(type: 'cultivation_count', targetValue: 1000)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 3000)],
        prerequisites: ['achievement_cultivation_200'],
      ),
      Task(
        id: 'achievement_layers_10',
        name: 'Ten Layers',
        description: 'Reach layer 10 of any realm',
        type: TaskType.achievement,
        priority: 10,
        conditions: [TaskCondition(type: 'total_layers', targetValue: 10)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 500)],
      ),
      Task(
        id: 'achievement_layers_50',
        name: 'Fifty Layers',
        description: 'Break through 50 layers total',
        type: TaskType.achievement,
        priority: 11,
        conditions: [TaskCondition(type: 'total_layers', targetValue: 50)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 2000)],
        prerequisites: ['achievement_layers_10'],
      ),
      Task(
        id: 'achievement_layers_100',
        name: 'Hundred Layers',
        description: 'Break through 100 layers total',
        type: TaskType.achievement,
        priority: 12,
        conditions: [TaskCondition(type: 'total_layers', targetValue: 100)],
        rewards: [TaskReward(type: RewardType.spiritStones, amount: 5000)],
        prerequisites: ['achievement_layers_50'],
      ),
    ];
  }

  // 获取玩家任务
  PlayerTask? getPlayerTask(String taskId) {
    try {
      return _playerTasks.firstWhere((pt) => pt.taskId == taskId);
    } catch (e) {
      return null;
    }
  }

  // 获取任务模板
  Task? getTask(String taskId) {
    try {
      return _allTasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  // 检查任务是否可以解锁
  bool _canUnlockTask(Task task) {
    // 检查前置任务
    for (final prerequisiteId in task.prerequisites) {
      final prerequisitePlayerTask = getPlayerTask(prerequisiteId);
      if (prerequisitePlayerTask?.status != TaskStatus.claimed) {
        return false;
      }
    }
    return true;
  }

  // 激活任务
  void activateTask(String taskId) {
    final task = getTask(taskId);
    if (task == null || !_canUnlockTask(task)) return;

    final existingPlayerTask = getPlayerTask(taskId);
    if (existingPlayerTask != null) return;

    final playerTask = PlayerTask(
      taskId: taskId,
      status: TaskStatus.active,
      startTime: DateTime.now(),
      progress: {},
    );

    _playerTasks.add(playerTask);
    _savePlayerTasks();
    notifyListeners();
    debugPrint('🎯 激活任务: ${task.name}');
  }

  // 更新任务进度
  void updateTaskProgress(String conditionType, int value) async {
    bool hasNewCompletion = false;

    for (final playerTask in _playerTasks) {
      if (playerTask.status != TaskStatus.active) continue;

      final task = getTask(playerTask.taskId);
      if (task == null) continue;

      // 检查任务是否包含此条件类型
      final hasCondition = task.conditions.any((c) => c.type == conditionType);
      if (!hasCondition) continue;

      // 更新进度
      final wasCompleted = playerTask.updateProgress(conditionType, value, task);
      if (wasCompleted) {
        hasNewCompletion = true;
        _newlyCompletedTasks.add(playerTask.taskId);
        // 播放任务完成音效
        AudioService().playAchievementSound();
        debugPrint('🎯 任务完成: ${task.name}');
      }
    }

    if (hasNewCompletion) {
      _savePlayerTasks();
      notifyListeners();
      
      // 自动同步到云端
      final playerId = await _apiService.getCloudPlayerId();
      if (playerId != null) {
        syncTasksToCloud(playerId);
      }
    }
  }

  // 增加任务进度
  void addTaskProgress(String conditionType, int amount) {
    bool hasNewCompletion = false;

    for (final playerTask in _playerTasks) {
      if (playerTask.status != TaskStatus.active) continue;

      final task = getTask(playerTask.taskId);
      if (task == null) continue;

      // 检查任务是否包含此条件类型
      final hasCondition = task.conditions.any((c) => c.type == conditionType);
      if (!hasCondition) continue;

      // 增加进度
      final wasCompleted = playerTask.addProgress(conditionType, amount, task);
      if (wasCompleted) {
        hasNewCompletion = true;
        _newlyCompletedTasks.add(playerTask.taskId);
        // 播放任务完成音效
        AudioService().playAchievementSound();
        debugPrint('🎯 任务完成: ${task.name}');
      }
    }

    if (hasNewCompletion) {
      _savePlayerTasks();
      notifyListeners();
    }
  }

  // 领取任务奖励
  Map<String, dynamic>? claimTaskReward(String taskId, Player player) {
    final playerTask = getPlayerTask(taskId);
    final task = getTask(taskId);
    
    if (playerTask == null || task == null || playerTask.status != TaskStatus.completed) {
      return null;
    }

    // 发放奖励
    Map<String, dynamic> rewards = {};
    for (final reward in task.rewards) {
      switch (reward.type) {
        case RewardType.spiritStones:
          player.spiritStones += reward.amount;
          rewards['spiritStones'] = reward.amount;
          break;
        case RewardType.experience:
          player.addExp(reward.amount);
          rewards['experience'] = reward.amount;
          break;
        case RewardType.equipment:
          // TODO: 实现装备奖励
          break;
        case RewardType.technique:
          // TODO: 实现功法奖励
          break;
      }
    }

    // 更新任务状态
    playerTask.status = TaskStatus.claimed;
    playerTask.claimedTime = DateTime.now();

    // 如果是可重复任务，重新激活
    if (task.repeatable) {
      _resetRepeatableTask(taskId);
    }

    _savePlayerTasks();
    notifyListeners();

    // 播放奖励音效
    AudioService().playCoinsSound();
    debugPrint('🎯 领取任务奖励: ${task.name}');

    return rewards;
  }

  // 重置可重复任务
  void _resetRepeatableTask(String taskId) {
    final task = getTask(taskId);
    if (task == null || !task.repeatable) return;

    // 移除旧的任务记录
    _playerTasks.removeWhere((pt) => pt.taskId == taskId);

    // 创建新的任务记录
    final newPlayerTask = PlayerTask(
      taskId: taskId,
      status: TaskStatus.active,
      startTime: DateTime.now(),
      progress: {},
    );

    _playerTasks.add(newPlayerTask);
  }

  // 刷新日常任务
  void _refreshDailyTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final task in _allTasks.where((t) => t.type == TaskType.daily)) {
      final playerTask = getPlayerTask(task.id);
      
      if (playerTask == null) {
        // 激活新的日常任务
        activateTask(task.id);
      } else if (playerTask.startTime != null) {
        final taskDate = DateTime(
          playerTask.startTime!.year,
          playerTask.startTime!.month,
          playerTask.startTime!.day,
        );
        
        // 如果任务不是今天的，重置任务
        if (taskDate.isBefore(today)) {
          _resetRepeatableTask(task.id);
        }
      }
    }
  }

  // 刷新周常任务
  void _refreshWeeklyTasks() {
    final now = DateTime.now();
    // 获取本周的开始时间（周一00:00）
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );

    for (final task in _allTasks.where((t) => t.type == TaskType.weekly)) {
      final playerTask = getPlayerTask(task.id);
      
      if (playerTask == null) {
        // 激活新的周常任务
        activateTask(task.id);
      } else if (playerTask.startTime != null) {
        // 如果任务开始时间早于本周开始，重置任务
        if (playerTask.startTime!.isBefore(weekStart)) {
          _resetRepeatableTask(task.id);
        }
      }
    }
  }

  // 激活新玩家的初始任务
  void _activateInitialTasks() {
    debugPrint('🎯 新玩家，激活初始任务...');
    
    // 激活第一个主线任务（在线时长5分钟）
    final firstMainTask = _allTasks.firstWhere(
      (task) => task.type == TaskType.main && task.prerequisites.isEmpty,
      orElse: () => _allTasks.first,
    );
    activateTask(firstMainTask.id);
    debugPrint('✅ 激活初始主线任务: ${firstMainTask.name}');
    
    // 激活所有日常任务
    for (final task in _allTasks.where((t) => t.type == TaskType.daily)) {
      activateTask(task.id);
    }
    debugPrint('✅ 激活所有日常任务');
    
    // 激活所有周常任务
    for (final task in _allTasks.where((t) => t.type == TaskType.weekly)) {
      activateTask(task.id);
    }
    debugPrint('✅ 激活所有周常任务');
    
    // 保存到本地
    _savePlayerTasks();
  }

  // 生成AI任务
  void generateAITasks(Player player, {int count = 3}) {
    try {
      debugPrint('🤖 开始生成AI任务...');
      final aiTasks = AITaskGenerator.generateTaskBatch(player, count);
      
      for (final task in aiTasks) {
        _allTasks.add(task);
        activateTask(task.id);
      }
      
      debugPrint('🤖 成功生成 ${aiTasks.length} 个AI任务');
      notifyListeners();
    } catch (e) {
      debugPrint('🤖 AI任务生成失败: $e');
    }
  }

  // 生成特殊事件任务
  void generateEventTask(String eventType, Player player) {
    try {
      final eventTask = AITaskGenerator.generateEventTask(eventType, player);
      _allTasks.add(eventTask);
      activateTask(eventTask.id);
      
      debugPrint('🤖 生成特殊事件任务: ${eventTask.name}');
      notifyListeners();
    } catch (e) {
      debugPrint('🤖 特殊事件任务生成失败: $e');
    }
  }

  // 智能任务推荐
  List<Task> getRecommendedTasks(Player player) {
    // 基于玩家当前状态推荐合适的任务
    final availableTasks = this.availableTasks;
    final recommendedTasks = <Task>[];
    
    // 优先推荐适合玩家等级的任务
    for (final task in availableTasks) {
      if (task.playerLevelRequired <= player.level) {
        recommendedTasks.add(task);
      }
    }
    
    // 按优先级排序
    recommendedTasks.sort((a, b) => b.priority.compareTo(a.priority));
    
    // 返回前5个推荐任务
    return recommendedTasks.take(5).toList();
  }

  // 清除新完成任务通知
  void clearNewlyCompletedTasks() {
    _newlyCompletedTasks.clear();
    notifyListeners();
  }

  // 保存玩家任务数据
  Future<void> _savePlayerTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = _playerTasks.map((task) => task.toJson()).toList();
      await prefs.setString('player_tasks', jsonEncode(tasksJson));
    } catch (e) {
      debugPrint('保存任务数据失败: $e');
    }
  }

  // 加载玩家任务数据
  Future<void> _loadPlayerTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString('player_tasks');
      
      if (tasksJson != null) {
        final tasksList = jsonDecode(tasksJson) as List;
        _playerTasks = tasksList.map((json) => PlayerTask.fromJson(json)).toList();
        
        // 清理过期或无效的任务
        _cleanupInvalidTasks();
      } else {
        _playerTasks = [];
        // 激活初始任务
        _activateInitialTasks();
      }
    } catch (e) {
      debugPrint('加载任务数据失败: $e');
      _playerTasks = [];
      _activateInitialTasks();
    }
  }


  // 清理无效任务
  void _cleanupInvalidTasks() {
    _playerTasks.removeWhere((playerTask) {
      final task = getTask(playerTask.taskId);
      if (task == null) return true;
      
      // 清理过期的任务
      if (playerTask.isExpired(task)) {
        debugPrint('🎯 清理过期任务: ${task.name}');
        return true;
      }
      
      return false;
    });
  }

  // 获取任务统计
  Map<String, int> getTaskStatistics() {
    return {
      'total': _allTasks.length,
      'active': availableTasks.length,
      'completed': completedTasks.length,
      'claimable': claimableTasks.length,
    };
  }

  // ==================== 云端同步功能 ====================

  /// 从云端加载任务数据
  Future<void> loadTasksFromCloud(String playerId) async {
    try {
      debugPrint('☁️ 从云端加载任务数据: $playerId');
      final data = await _apiService.getPlayerTasks(playerId);
      
      if (data != null && data['tasks'] != null && (data['tasks'] as List).isNotEmpty) {
        final cloudTasks = data['tasks'] as List;
        _playerTasks = cloudTasks.map((taskData) {
          return PlayerTask(
            taskId: taskData['taskId'] ?? '',
            status: _parseTaskStatus(taskData['status']),
            progress: Map<String, int>.from(taskData['progress'] ?? {}),
            startTime: taskData['startTime'] != null 
                ? DateTime.parse(taskData['startTime']) 
                : null,
          );
        }).toList();
        
        debugPrint('✅ 从云端加载了 ${_playerTasks.length} 个任务');
        notifyListeners();
      } else {
        debugPrint('⚠️ 云端没有任务数据，激活初始任务');
        // 新玩家，激活初始任务
        _activateInitialTasks();
        // 立即同步到云端
        await syncTasksToCloud(playerId);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ 从云端加载任务失败: $e');
      // 加载失败也激活初始任务
      if (_playerTasks.isEmpty) {
        _activateInitialTasks();
        notifyListeners();
      }
    }
  }

  /// 同步任务数据到云端
  Future<void> syncTasksToCloud(String playerId) async {
    // 如果定时器已停止，不执行同步
    if (_syncTimer == null) {
      return;
    }
    
    try {
      final tasksData = _playerTasks.map((task) => {
        'taskId': task.taskId,
        'status': task.status.toString().split('.').last,
        'progress': task.progress,
        'startTime': task.startTime?.toIso8601String(),
      }).toList();
      
      final success = await _apiService.updateTaskProgress(playerId, tasksData);
      if (success) {
        debugPrint('✅ 任务数据已同步到云端');
      } else {
        debugPrint('⚠️ 任务数据同步失败');
      }
    } catch (e) {
      debugPrint('❌ 同步任务到云端失败: $e');
    }
  }

  /// 领取奖励并同步到云端
  Future<void> claimRewardAndSync(String playerId, String taskId, Player player) async {
    try {
      // 本地领取奖励
      claimTaskReward(taskId, player);
      
      // 同步到云端
      final success = await _apiService.claimTaskReward(playerId, taskId);
      if (success) {
        debugPrint('✅ 任务奖励已同步到云端');
      }
    } catch (e) {
      debugPrint('❌ 同步任务奖励失败: $e');
    }
  }

  /// 启动自动同步（每30秒同步一次）
  void startAutoSync(String playerId) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      syncTasksToCloud(playerId);
    });
    debugPrint('🔄 任务自动同步已启动');
  }

  /// 停止自动同步
  void stopAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
    debugPrint('⏹️ 任务自动同步已停止');
  }

  /// 解析任务状态
  TaskStatus _parseTaskStatus(String? status) {
    switch (status) {
      case 'active':
        return TaskStatus.active;
      case 'completed':
        return TaskStatus.completed;
      case 'claimed':
        return TaskStatus.claimed;
      default:
        return TaskStatus.active;
    }
  }

  @override
  void dispose() {
    stopAutoSync();
    super.dispose();
  }
}
