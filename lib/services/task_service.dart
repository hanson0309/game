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
    _allTasks = [
      // === 在线时长任务（递进式，不循环）===
      Task(
        id: 'online_time_5min',
        name: '初入江湖',
        description: '在线时长达到5分钟',
        type: TaskType.main,
        priority: 1,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 300), // 5分钟
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 100),
          TaskReward(type: RewardType.experience, amount: 50),
        ],
      ),
      
      Task(
        id: 'online_time_15min',
        name: '小有所成',
        description: '在线时长达到15分钟',
        type: TaskType.main,
        priority: 2,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 900), // 15分钟
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 250),
          TaskReward(type: RewardType.experience, amount: 150),
        ],
        prerequisites: ['online_time_5min'],
      ),
      
      Task(
        id: 'online_time_30min',
        name: '勤修苦练',
        description: '在线时长达到30分钟',
        type: TaskType.main,
        priority: 3,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 1800), // 30分钟
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 500),
          TaskReward(type: RewardType.experience, amount: 300),
        ],
        prerequisites: ['online_time_15min'],
      ),
      
      Task(
        id: 'online_time_1hour',
        name: '专心致志',
        description: '在线时长达到1小时',
        type: TaskType.main,
        priority: 4,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 3600), // 1小时
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 1000),
          TaskReward(type: RewardType.experience, amount: 600),
        ],
        prerequisites: ['online_time_30min'],
      ),
      
      Task(
        id: 'online_time_2hour',
        name: '废寝忘食',
        description: '在线时长达到2小时',
        type: TaskType.main,
        priority: 5,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 7200), // 2小时
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 2000),
          TaskReward(type: RewardType.experience, amount: 1200),
        ],
        prerequisites: ['online_time_1hour'],
      ),
      
      Task(
        id: 'online_time_4hour',
        name: '修仙狂人',
        description: '在线时长达到4小时',
        type: TaskType.main,
        priority: 6,
        conditions: [
          TaskCondition(type: 'online_time', targetValue: 14400), // 4小时
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 4000),
          TaskReward(type: RewardType.experience, amount: 2500),
        ],
        prerequisites: ['online_time_2hour'],
      ),
      
      // === 日常任务 ===
      Task(
        id: 'daily_map_explore',
        name: '地图探索',
        description: '在地图中探索5分钟',
        type: TaskType.daily,
        priority: 1,
        conditions: [
          TaskCondition(type: 'exploration_time', targetValue: 300), // 5分钟
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 100),
          TaskReward(type: RewardType.experience, amount: 50),
        ],
        repeatable: true,
        timeLimit: 86400,
      ),
      
      Task(
        id: 'daily_shop_visit',
        name: '商店购物',
        description: '在商店购买任意物品',
        type: TaskType.daily,
        priority: 3,
        conditions: [
          TaskCondition(type: 'shop_purchase', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 80),
        ],
        repeatable: true,
        timeLimit: 86400,
      ),

      // === 主线任务 ===
      Task(
        id: 'main_first_cultivation',
        name: '修仙之路',
        description: '进行第一次修炼',
        type: TaskType.main,
        priority: 1,
        conditions: [
          TaskCondition(type: 'cultivation_count', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 200),
          TaskReward(type: RewardType.experience, amount: 100),
        ],
      ),

      Task(
        id: 'main_reach_level_2',
        name: '初入修仙',
        description: '达到筑基期境界',
        type: TaskType.main,
        priority: 2,
        conditions: [
          TaskCondition(type: 'level_reach', targetValue: 2),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 500),
          TaskReward(type: RewardType.experience, amount: 300),
        ],
        prerequisites: ['main_first_cultivation'],
      ),

      Task(
        id: 'main_learn_technique',
        name: '功法入门',
        description: '学会第一个功法',
        type: TaskType.main,
        priority: 3,
        conditions: [
          TaskCondition(type: 'technique_count', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 400),
          TaskReward(type: RewardType.experience, amount: 200),
        ],
        prerequisites: ['main_reach_level_2'],
      ),

      Task(
        id: 'main_explore_map',
        name: '初探江湖',
        description: '进入地图探索',
        type: TaskType.main,
        priority: 4,
        conditions: [
          TaskCondition(type: 'map_entered', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 300),
        ],
        prerequisites: ['main_learn_technique'],
      ),

      Task(
        id: 'main_first_purchase',
        name: '商道初识',
        description: '在商店购买第一件物品',
        type: TaskType.main,
        priority: 5,
        conditions: [
          TaskCondition(type: 'shop_purchase', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 250),
        ],
      ),

      Task(
        id: 'main_reach_level_3',
        name: '修仙有成',
        description: '达到金丹期境界',
        type: TaskType.main,
        priority: 6,
        conditions: [
          TaskCondition(type: 'level_reach', targetValue: 3),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 1000),
          TaskReward(type: RewardType.experience, amount: 500),
        ],
        prerequisites: ['main_explore_map'],
      ),

      Task(
        id: 'main_use_item',
        name: '丹药妙用',
        description: '使用一次道具',
        type: TaskType.main,
        priority: 7,
        conditions: [
          TaskCondition(type: 'item_used', targetValue: 1),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 300),
        ],
      ),

      // === 周常任务 ===
      Task(
        id: 'weekly_technique_upgrade',
        name: '功法精进',
        description: '本周升级功法3次',
        type: TaskType.weekly,
        priority: 2,
        conditions: [
          TaskCondition(type: 'technique_upgrade', targetValue: 3),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 800),
          TaskReward(type: RewardType.experience, amount: 400),
        ],
        repeatable: true,
        timeLimit: 604800,
      ),

      Task(
        id: 'weekly_exploration',
        name: '江湖游历',
        description: '本周在地图探索30分钟',
        type: TaskType.weekly,
        priority: 3,
        conditions: [
          TaskCondition(type: 'exploration_time', targetValue: 1800), // 30分钟
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 1200),
        ],
        repeatable: true,
        timeLimit: 604800,
      ),

      Task(
        id: 'weekly_shopping',
        name: '资源采购',
        description: '本周在商店购买10次',
        type: TaskType.weekly,
        priority: 4,
        conditions: [
          TaskCondition(type: 'shop_purchase', targetValue: 10),
        ],
        rewards: [
          TaskReward(type: RewardType.spiritStones, amount: 600),
        ],
        repeatable: true,
        timeLimit: 604800,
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
