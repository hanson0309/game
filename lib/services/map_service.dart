import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../models/map_area.dart';
import '../models/online_player.dart';
import '../models/player.dart';
import 'battle_service.dart';

class MapService extends ChangeNotifier {
  MapState? _currentMapState;
  Timer? _enemySpawnTimer;
  Timer? _enemyRespawnTimer;
  final BattleService _battleService;
  final Random _random = Random();
  bool _isDisposed = false; // 标记是否已被 dispose

  // 自动战斗相关
  bool _isAutoExploring = false;
  Timer? _autoExploreTimer;
  Function(List<String>)? onAutoBattleTriggered;

  // 平滑移动相关
  bool _isSmoothMoving = false;
  bool _isManualControl = false; // 手动控制标志
  Timer? _smoothMoveTimer;
  MapPosition? _targetPosition;
  double _moveSpeed = 4.0; // 每次移动的像素数
  int _currentPlayerLevel = 1; // 存储当前玩家等级

  // 敌人移动相关
  Timer? _enemyMoveTimer;
  Timer? _enemySmoothMoveTimer;
  Map<String, MapPosition> _enemyTargets = {}; // 存储每个敌人的目标位置

  // 战斗状态管理
  bool _isInBattle = false;
  List<MapEnemy> _battleEnemies = [];
  Timer? _battleTimer;
  double _escapeRange = 300.0;
  bool _battleTriggerPending = false; // 防止重复触发战斗
  
  // 当前战斗的敌人ID列表（用于BattleService）
  List<String> _currentBattleEnemyIds = [];
  Function(List<MapEnemy>)? onBattleStartRequested; // 请求开始战斗的回调（需要GameProvider提供Player）
  Function(double)? onPlayerTakeDamage;
  Function()? onPlayerAttack;
  Function(String)? onEnemyAttack;
  Function(String, int)? onMaterialDrop;
  Function(int, int)? onRewardGained; // 回调：(经验值, 灵石数量)
  Function(String)? onBattleLog; // 战斗日志回调
  
  // 屏幕信息，用于自适应攻击距离
  double _screenWidth = 0;
  double _screenHeight = 0;
  double _devicePixelRatio = 1.0;
  
  // 地图缩放比例
  double _mapScale = 1.0;
  
  // 多人系统相关
  final Map<String, OnlinePlayer> _onlinePlayers = {}; // 在线玩家列表
  String? _currentMapId; // 当前地图ID
  Timer? _positionSyncTimer; // 位置同步定时器
  Function(MapPosition)? onPlayerPositionChanged; // 🆕 玩家位置变化回调

  MapService(this._battleService);

  // 设置屏幕信息，用于自适应攻击距离计算
  void setScreenInfo(double width, double height, double pixelRatio) {
    _screenWidth = width;
    _screenHeight = height;
    _devicePixelRatio = pixelRatio;
  }
  
  // 设置地图缩放比例
  void setMapScale(double scale) {
    _mapScale = scale;
  }

  // 根据屏幕尺寸动态调整攻击距离，确保手机和网页体验一致
  double _calculateBattleRange(int playerLevel, int enemyLevel) {
    // 获取屏幕信息来动态调整攻击距离
    // 这样可以确保在不同设备上的视觉体验一致
    double baseRange = _getAdaptiveBattleRange();
    
    // 根据地图缩放调整攻击范围
    // 地图缩小时（scale < 1），攻击范围也要相应减小
    // 地图放大时（scale > 1），攻击范围也要相应增大
    return baseRange * _mapScale;
  }
  
  // 根据设备类型和屏幕尺寸计算自适应攻击距离
  double _getAdaptiveBattleRange() {
    // 如果屏幕信息未设置，使用默认值
    if (_screenWidth == 0 || _screenHeight == 0) {
      return 280.0;
    }
    
    // 计算屏幕对角线长度（逻辑像素）
    double screenDiagonal = sqrt(_screenWidth * _screenWidth + _screenHeight * _screenHeight);
    
    // 根据屏幕大小调整攻击距离
    // 手机屏幕（对角线 < 800）：较小的攻击距离
    // 平板屏幕（对角线 800-1200）：中等攻击距离  
    // 网页/大屏（对角线 > 1200）：较大的攻击距离
    
    double adaptiveRange;
    if (screenDiagonal < 800) {
      // 手机屏幕：使用较小的攻击距离
      adaptiveRange = 200.0;
    } else if (screenDiagonal < 1200) {
      // 平板屏幕：使用中等攻击距离
      adaptiveRange = 280.0;
    } else {
      // 大屏幕/网页：使用较大的攻击距离
      adaptiveRange = 360.0;
    }
    
    // 根据设备像素比进一步微调
    // 高密度屏幕可能需要稍微调整
    double pixelRatioFactor = 1.0 + (_devicePixelRatio - 2.0) * 0.1;
    adaptiveRange *= pixelRatioFactor.clamp(0.8, 1.2);
    
    return adaptiveRange;
  }

  MapState? get currentMapState => _currentMapState;
  bool get isAutoExploring => _isAutoExploring;
  bool get isInBattle => _isInBattle;
  List<MapEnemy> get battleEnemies => _battleEnemies;

  // 进入地图区域
  void enterArea(String areaId, {MapPosition? startPosition}) {
    if (_isDisposed) return;

    final area = MapArea.predefinedAreas.firstWhere(
      (a) => a.id == areaId,
      orElse: () => MapArea.predefinedAreas.first,
    );

    final playerPos = startPosition ?? MapPosition(
      x: area.width / 2,
      y: area.height / 2,
    );

    _currentMapState = MapState(
      currentAreaId: areaId,
      playerPosition: playerPos,
      enemies: [],
      lastUpdate: DateTime.now(),
    );

    // 生成初始敌人
    _generateInitialEnemies(area);

    // 启动敌人生成定时器
    _startEnemySpawnTimer(area);

    // 启动敌人复活定时器
    _startEnemyRespawnTimer(area);

    // 启动敌人移动定时器
    _startEnemyMoveTimer(area);

    // 启动敌人平滑移动定时器
    _startEnemySmoothMoveTimer();

    // 自动开始巡逻
    startAutoExplore();

    notifyListeners();
    debugPrint('🗺️ 进入地图区域: ${area.name}');
  }

  // 离开当前地图区域
  void exitArea() {
    _stopAllTimers();
    _currentMapState = null;
    if (!_isDisposed) {
      notifyListeners();
    }
    debugPrint('🗺️ 离开地图区域');
  }

  // 移动玩家位置
  void movePlayer(MapPosition newPosition, {bool isManual = false, int playerLevel = 1}) {
    if (_currentMapState == null || _isDisposed) return;

    final area = _getCurrentArea();
    if (area == null) return;

    // 更新玩家等级
    _currentPlayerLevel = playerLevel;

    // 如果是手动控制，停止平滑移动
    if (isManual) {
      _isManualControl = true;
      _stopSmoothMove();
    }

    // 限制玩家在地图边界内
    final clampedPosition = MapPosition(
      x: newPosition.x.clamp(0, area.width),
      y: newPosition.y.clamp(0, area.height),
    );

    _currentMapState = _currentMapState!.copyWith(
      playerPosition: clampedPosition,
      lastUpdate: DateTime.now(),
    );

    // 🆕 通知位置变化（用于多人同步）
    onPlayerPositionChanged?.call(clampedPosition);

    // 检查是否触发战斗
    _checkForBattleTrigger(area, playerLevel: _currentPlayerLevel);

    notifyListeners();
  }

  // 开始自动探索
  void startAutoExplore() {
    if (_currentMapState == null || _isAutoExploring || _isDisposed) return;

    _isAutoExploring = true;
    _isManualControl = false; // 重置手动控制标志
    _autoExploreTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _performAutoExploreStep();
    });

    notifyListeners();
    //debugPrint('🤖 开始自动探索');
  }

  // 停止自动探索
  void stopAutoExplore() {
    _isAutoExploring = false;
    _autoExploreTimer?.cancel();
    _autoExploreTimer = null;
    _stopSmoothMove();
    if (!_isDisposed) {
      notifyListeners();
    }
    //debugPrint('🤖 停止自动探索');
  }

  // 执行自动探索步骤
  void _performAutoExploreStep() {
    if (_currentMapState == null || _isSmoothMoving) return;
    
    // 战斗时停止自动探索
    if (_isInBattle) return;

    final area = _getCurrentArea();
    if (area == null) return;

    // 只进行随机移动探索，不主动寻找敌人
    _performRandomMove(area);
  }

  // 随机移动
  void _performRandomMove(MapArea area) {
    final moveDistance = 40.0 + _random.nextDouble() * 60.0; // 随机距离40-100像素
    final angle = _random.nextDouble() * 2 * pi;
    
    final targetPosition = MapPosition(
      x: _currentMapState!.playerPosition.x + cos(angle) * moveDistance,
      y: _currentMapState!.playerPosition.y + sin(angle) * moveDistance,
    );

    // 确保目标位置在地图边界内
    final clampedTarget = MapPosition(
      x: targetPosition.x.clamp(0, area.width),
      y: targetPosition.y.clamp(0, area.height),
    );

    _startSmoothMoveToTarget(clampedTarget);
  }

  // 获取到目标的方向向量
  MapPosition _getDirectionToTarget(MapPosition target, [MapPosition? from]) {
    final startPos = from ?? _currentMapState!.playerPosition;
    final dx = target.x - startPos.x;
    final dy = target.y - startPos.y;
    final distance = sqrt(dx * dx + dy * dy);
    
    if (distance == 0) return const MapPosition(x: 0, y: 0);
    
    return MapPosition(x: dx / distance, y: dy / distance);
  }


  // 检查战斗触发
  void _checkForBattleTrigger(MapArea area, {int playerLevel = 1}) {
    if (_currentMapState == null) return;

    // 如果已经在战斗中，检查逃跑条件
    if (_isInBattle) {
      _checkBattleEnd();
      return;
    }

    // 如果战斗触发待处理，不要重复触发
    if (_battleTriggerPending) {
      return;
    }

    final battleRange = _calculateBattleRange(playerLevel, 1);
    debugPrint('🔍 战斗范围: $battleRange, 玩家等级: $playerLevel, 地图缩放: $_mapScale');

    final nearbyEnemies = _currentMapState!.enemies.where((enemy) {
      if (!enemy.isAlive) return false;
      final distance = _currentMapState!.playerPosition.distanceTo(enemy.position);
      final enemyBattleRange = _calculateBattleRange(playerLevel, enemy.level);
      final isInRange = distance <= enemyBattleRange;
      if (distance < 500) { // 只记录距离较近的敌人
        debugPrint('🔍 敌人 ${enemy.enemyId}: 距离=$distance, 战斗范围=$enemyBattleRange, 在范围内=$isInRange');
      }
      return isInRange;
    }).toList();

    debugPrint('🔍 检查战斗触发: 附近敌人数=${nearbyEnemies.length}, 总敌人数=${_currentMapState!.enemies.length}, 存活敌人数=${_currentMapState!.enemies.where((e) => e.isAlive).length}');

    if (nearbyEnemies.isNotEmpty) {
      _battleTriggerPending = true; // 设置标志防止重复触发
      debugPrint('🎯 检测到附近敌人: ${nearbyEnemies.length}个，准备触发战斗');
      debugPrint('🎯 onBattleStartRequested 回调是否存在: ${onBattleStartRequested != null}');
      // 需要Player对象来开始战斗
      // 使用 addPostFrameCallback 避免在构建阶段触发战斗
      WidgetsBinding.instance.addPostFrameCallback((_) {
        debugPrint('🎯 PostFrameCallback 执行，调用 onBattleStartRequested 回调');
        onBattleStartRequested?.call(nearbyEnemies);
      });
    }
  }

  // 开始战斗 - 使用简化的BattleService
  void _startBattle(List<MapEnemy> enemies, Player player) {
    if (_isDisposed) return;

    debugPrint('🎯 _startBattle 被调用，敌人数量: ${enemies.length}');
    _isInBattle = true;
    _battleTriggerPending = false; // 重置触发标志
    _battleEnemies = enemies;
    _currentBattleEnemyIds = enemies.map((e) => e.enemyId).toList();
    debugPrint('🎯 敌人ID列表: $_currentBattleEnemyIds');

    // 停止自动探索
    stopAutoExplore();

    // 设置BattleService回调
    _battleService.onPlayerDamaged = (damage) {
      debugPrint('🩸 玩家受到 $damage 点伤害');
      onPlayerTakeDamage?.call(damage.toDouble());
    };

    _battleService.onEnemyDamaged = (enemyId, damage) {
      debugPrint('⚔️ 敌人 $enemyId 受到 $damage 点伤害');
      // 更新地图上敌人的血量显示
      _syncEnemyHealth(enemyId, damage);
    };

    _battleService.onBattleWon = (exp, gold) {
      debugPrint('🎉 战斗胜利！经验: $exp, 金币: $gold');
      onRewardGained?.call(exp, gold);
    };

    _battleService.onBattleStart = () {
      debugPrint('⚔️ BattleService 战斗开始回调');
    };

    _battleService.onBattleEnd = () {
      debugPrint('⚔️ BattleService 战斗结束回调');
      _handleBattleEnd();
    };

    // 使用BattleService开始战斗
    debugPrint('🎯 调用 BattleService.startBattle');
    _battleService.startBattle(player, _currentBattleEnemyIds);

    if (!_isDisposed) {
      notifyListeners();
    }
    debugPrint('⚔️ MapService 战斗初始化完成');
  }
  
  // 公共方法：外部通过回调传入Player后开始战斗
  void startBattleWithPlayer(List<MapEnemy> enemies, Player player) {
    _startBattle(enemies, player);
  }

  // 同步敌人血量到地图显示
  void _syncEnemyHealth(String enemyId, int damage) {
    if (_isDisposed) return;

    // 找到对应的地图敌人并更新血量
    for (int i = 0; i < _battleEnemies.length; i++) {
      if (_battleEnemies[i].enemyId.contains(enemyId.split('_')[0])) {
        final newHealth = (_battleEnemies[i].currentHealth - damage).clamp(0.0, _battleEnemies[i].maxHealth);
        _battleEnemies[i] = _battleEnemies[i].copyWith(currentHealth: newHealth);
        break;
      }
    }
    notifyListeners();
  }

  // 检查战斗结束条件
  void _checkBattleEnd() {
    if (!_isInBattle || _currentMapState == null) return;

    // 检查逃跑条件
    final playerPos = _currentMapState!.playerPosition;
    final adjustedEscapeRange = _escapeRange * _mapScale;
    final canEscape = _battleEnemies.every((enemy) {
      final distance = playerPos.distanceTo(enemy.position);
      return distance > adjustedEscapeRange;
    });

    if (canEscape) {
      _battleService.clearBattle();
      _handleBattleEnd();
      debugPrint('🏃 逃跑成功！');
    }
  }

  // 处理战斗结束
  void _handleBattleEnd() {
    if (_isDisposed) return;

    _isInBattle = false;
    _battleTriggerPending = false; // 重置触发标志
    _battleTimer?.cancel();
    _battleTimer = null;

    // 将战斗敌人标记为死亡
    if (_currentMapState != null) {
      final updatedEnemies = _currentMapState!.enemies.map((enemy) {
        if (_battleEnemies.any((be) => be.id == enemy.id)) {
          return enemy.copyWith(
            isAlive: false,
            lastRespawnTime: DateTime.now(),
            currentHealth: 0,
          );
        }
        return enemy;
      }).toList();

      _currentMapState = _currentMapState!.copyWith(
        enemies: updatedEnemies,
        lastUpdate: DateTime.now(),
      );
    }

    _battleEnemies.clear();
    _currentBattleEnemyIds.clear();

    if (!_isAutoExploring && !_isDisposed) {
      startAutoExplore();
    }

    notifyListeners();
  }

  // 生成初始敌人
  void _generateInitialEnemies(MapArea area) {
    final enemies = <MapEnemy>[];
    final enemyCount = _random.nextInt(area.maxEnemyCount ~/ 2) + area.maxEnemyCount ~/ 2;

    for (int i = 0; i < enemyCount; i++) {
      final enemy = _generateRandomEnemy(area, i);
      enemies.add(enemy);
    }

    _currentMapState = _currentMapState!.copyWith(
      enemies: enemies,
      lastUpdate: DateTime.now(),
    );

    debugPrint('🎯 生成初始敌人: $enemyCount 个');
  }

  // 生成随机敌人
  MapEnemy _generateRandomEnemy(MapArea area, int index) {
    final enemyType = area.enemyTypes[_random.nextInt(area.enemyTypes.length)];
    final level = _random.nextInt(area.maxEnemyLevel - area.minEnemyLevel + 1) + area.minEnemyLevel;
    
    // 生成随机位置，避免与玩家太近
    MapPosition position;
    int attempts = 0;
    do {
      position = MapPosition(
        x: _random.nextDouble() * area.width,
        y: _random.nextDouble() * area.height,
      );
      attempts++;
    } while (attempts < 10 && _currentMapState != null &&
             _currentMapState!.playerPosition.distanceTo(position) < area.enemyDetectionRange * 2);

    // 根据区域选择敌人模板ID
    final enemyTemplates = _getEnemyTemplatesForArea(area.id);
    final enemyId = enemyTemplates.isNotEmpty
        ? enemyTemplates[_random.nextInt(enemyTemplates.length)]
        : 'wild_wolf';

    // 根据等级计算血量：基础50 + 等级*20
    final maxHealth = 50.0 + level * 20.0;

    return MapEnemy(
      id: 'map_enemy_${area.id}_$index',
      enemyId: enemyId,
      position: position,
      level: level,
      type: enemyType,
      isAlive: true,
      currentHealth: maxHealth,
      maxHealth: maxHealth,
    );
  }

  // 根据区域获取敌人模板ID列表
  List<String> _getEnemyTemplatesForArea(String areaId) {
    switch (areaId) {
      case 'newbie_village':
        return ['wild_wolf', 'forest_goblin'];
      case 'dark_forest':
        return ['forest_goblin', 'stone_golem'];
      case 'spirit_cave':
        return ['stone_golem', 'shadow_assassin'];
      case 'ancient_ruins':
        return ['shadow_assassin', 'fire_dragon'];
      default:
        return ['wild_wolf'];
    }
  }

  // 启动敌人生成定时器
  void _startEnemySpawnTimer(MapArea area) {
    _enemySpawnTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _spawnNewEnemies(area);
    });
  }

  // 启动敌人复活定时器
  void _startEnemyRespawnTimer(MapArea area) {
    _enemyRespawnTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _respawnDeadEnemies(area);
    });
  }

  // 生成新敌人
  void _spawnNewEnemies(MapArea area) {
    if (_currentMapState == null || _isDisposed) return;

    final currentAliveCount = _currentMapState!.enemies.where((e) => e.isAlive).length;
    if (currentAliveCount >= area.maxEnemyCount) return;

    final spawnCount = min(2, area.maxEnemyCount - currentAliveCount);
    final newEnemies = List.generate(spawnCount, (index) {
      return _generateRandomEnemy(area, _currentMapState!.enemies.length + index);
    });

    _currentMapState = _currentMapState!.copyWith(
      enemies: [..._currentMapState!.enemies, ...newEnemies],
      lastUpdate: DateTime.now(),
    );

    notifyListeners();
    // debugPrint('🆕 生成新敌人: $spawnCount 个'); // 已注释：减少日志输出
  }

  // 复活死亡敌人
  void _respawnDeadEnemies(MapArea area) {
    if (_currentMapState == null || _isDisposed) return;

    final now = DateTime.now();
    final respawnDelay = const Duration(minutes: 2); // 2分钟后复活

    final updatedEnemies = _currentMapState!.enemies.map((enemy) {
      if (!enemy.isAlive &&
          enemy.lastRespawnTime != null &&
          now.difference(enemy.lastRespawnTime!) >= respawnDelay) {

        // 重新生成位置
        final newPosition = MapPosition(
          x: _random.nextDouble() * area.width,
          y: _random.nextDouble() * area.height,
        );

        return enemy.copyWith(
          isAlive: true,
          position: newPosition,
          lastRespawnTime: null,
          currentHealth: enemy.maxHealth, // 复活时恢复满血
        );
      }
      return enemy;
    }).toList();

    final respawnedCount = updatedEnemies.where((e) => e.isAlive).length -
                          _currentMapState!.enemies.where((e) => e.isAlive).length;

    if (respawnedCount > 0) {
      _currentMapState = _currentMapState!.copyWith(
        enemies: updatedEnemies,
        lastUpdate: DateTime.now(),
      );

      notifyListeners();
      // debugPrint('♻️ 复活敌人: $respawnedCount 个'); // 已注释：减少日志输出
    }
  }

  // 启动敌人移动定时器
  void _startEnemyMoveTimer(MapArea area) {
    _enemyMoveTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _moveEnemies(area);
    });
  }

  // 设置敌人移动目标
  void _moveEnemies(MapArea area) {
    if (_currentMapState == null) return;

    for (final enemy in _currentMapState!.enemies) {
      if (!enemy.isAlive) continue;

      // 随机移动敌人
      final moveDistance = 30.0 + _random.nextDouble() * 60.0; // 30-90像素随机移动
      final angle = _random.nextDouble() * 2 * pi;
      
      final targetPosition = MapPosition(
        x: enemy.position.x + cos(angle) * moveDistance,
        y: enemy.position.y + sin(angle) * moveDistance,
      );

      // 确保敌人不会移出地图边界
      final clampedTarget = MapPosition(
        x: targetPosition.x.clamp(0, area.width),
        y: targetPosition.y.clamp(0, area.height),
      );

      // 设置敌人的目标位置
      _enemyTargets[enemy.id] = clampedTarget;
    }

    // debugPrint('👹 设置敌人移动目标: ${_enemyTargets.length} 个敌人'); // 已注释：减少日志输出
  }

  // 启动敌人平滑移动定时器
  void _startEnemySmoothMoveTimer() {
    _enemySmoothMoveTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      _performEnemySmoothMove();
    });
  }

  // 执行敌人平滑移动
  void _performEnemySmoothMove() {
    if (_currentMapState == null || _enemyTargets.isEmpty || _isDisposed) return;

    // 战斗时停止敌人移动
    if (_isInBattle) return;

    bool hasMovement = false;
    final updatedEnemies = _currentMapState!.enemies.map((enemy) {
      if (!enemy.isAlive || !_enemyTargets.containsKey(enemy.id)) {
        return enemy;
      }

      final targetPos = _enemyTargets[enemy.id]!;
      final currentPos = enemy.position;

      // 计算到目标的距离
      final distance = currentPos.distanceTo(targetPos);

      // 如果已经很接近目标，停止移动
      if (distance <= 2.0) {
        _enemyTargets.remove(enemy.id);
        return enemy.copyWith(position: targetPos);
      }

      // 计算移动方向
      final direction = _getDirectionToTarget(targetPos, currentPos);

      // 敌人移动速度比玩家慢一些
      final enemyMoveSpeed = 1.8;

      // 计算新位置
      final newPosition = MapPosition(
        x: currentPos.x + direction.x * enemyMoveSpeed,
        y: currentPos.y + direction.y * enemyMoveSpeed,
      );

      hasMovement = true;
      return enemy.copyWith(position: newPosition);
    }).toList();

    if (hasMovement) {
      _currentMapState = _currentMapState!.copyWith(
        enemies: updatedEnemies,
        lastUpdate: DateTime.now(),
      );
      notifyListeners();
    }
  }


  // 获取当前区域
  MapArea? _getCurrentArea() {
    if (_currentMapState == null) return null;
    return MapArea.predefinedAreas.firstWhere(
      (area) => area.id == _currentMapState!.currentAreaId,
      orElse: () => MapArea.predefinedAreas.first,
    );
  }

  // 开始平滑移动到目标位置
  void _startSmoothMoveToTarget(MapPosition target) {
    if (_isSmoothMoving || _isManualControl) return; // 手动控制时不启动平滑移动

    _targetPosition = target;
    _isSmoothMoving = true;
    
    _smoothMoveTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      _performSmoothMoveStep();
    });
  }

  // 执行平滑移动步骤
  void _performSmoothMoveStep() {
    // 防止在 disposed 后执行
    if (_isDisposed) return;
    
    if (_currentMapState == null || _targetPosition == null) {
      _stopSmoothMove();
      return;
    }
    
    // 战斗时停止平滑移动
    if (_isInBattle) {
      _stopSmoothMove();
      return;
    }

    final currentPos = _currentMapState!.playerPosition;
    final targetPos = _targetPosition!;
    
    // 计算到目标的距离
    final distance = currentPos.distanceTo(targetPos);
    
    // 如果已经很接近目标，停止移动
    if (distance <= _moveSpeed) {
      movePlayer(targetPos);
      _stopSmoothMove();
      return;
    }

    // 计算移动方向
    final direction = _getDirectionToTarget(targetPos);
    
    // 动态调整移动速度 - 接近目标时减速，远离时加速
    double currentSpeed = _moveSpeed;
    if (distance < 25) {
      // 接近目标时减速到60%
      currentSpeed = _moveSpeed * 0.6;
    } else if (distance > 80) {
      // 距离较远时加速到130%
      currentSpeed = _moveSpeed * 1.3;
    }
    
    // 计算新位置
    final newPosition = MapPosition(
      x: currentPos.x + direction.x * currentSpeed,
      y: currentPos.y + direction.y * currentSpeed,
    );

    movePlayer(newPosition);
  }

  // 停止平滑移动
  void _stopSmoothMove() {
    _isSmoothMoving = false;
    _smoothMoveTimer?.cancel();
    _smoothMoveTimer = null;
    _targetPosition = null;
  }

  // 停止所有定时器
  void _stopAllTimers() {
    _enemySpawnTimer?.cancel();
    _enemyRespawnTimer?.cancel();
    _autoExploreTimer?.cancel();
    _enemyMoveTimer?.cancel();
    _enemySmoothMoveTimer?.cancel();
    _battleTimer?.cancel();
    _positionSyncTimer?.cancel();
    _stopSmoothMove();
    _enemySpawnTimer = null;
    _enemyRespawnTimer = null;
    _autoExploreTimer = null;
    _enemyMoveTimer = null;
    _enemySmoothMoveTimer = null;
    _battleTimer = null;
    _positionSyncTimer = null;
    _enemyTargets.clear();
    _isAutoExploring = false;
    _isInBattle = false;
    _battleEnemies.clear();
  }
  
  // ==================== 多人系统方法 ====================
  
  /// 获取在线玩家列表
  List<OnlinePlayer> get onlinePlayers => _onlinePlayers.values.toList();
  
  /// 获取当前地图ID
  String? get currentMapId => _currentMapId;
  
  /// 设置当前地图ID
  void setCurrentMapId(String mapId) {
    _currentMapId = mapId;
  }
  
  /// 添加或更新在线玩家
  void updateOnlinePlayer(OnlinePlayer player) {
    if (_isDisposed) return;
    _onlinePlayers[player.playerId] = player;
    notifyListeners();
  }

  /// 移除在线玩家
  void removeOnlinePlayer(String playerId) {
    if (_isDisposed) return;
    _onlinePlayers.remove(playerId);
    notifyListeners();
  }

  /// 更新玩家位置
  void updatePlayerPosition(String playerId, double x, double y) {
    if (_isDisposed) return;
    final player = _onlinePlayers[playerId];
    if (player != null) {
      _onlinePlayers[playerId] = player.copyWithPosition(x, y);
      //debugPrint('✅ 更新玩家位置成功: $playerId, 当前列表大小: ${_onlinePlayers.length}');
      notifyListeners();
    } else {
      debugPrint('⚠️ 未找到玩家: $playerId, 当前列表: ${_onlinePlayers.keys.toList()}');
    }
  }

  /// 清空所有在线玩家
  void clearOnlinePlayers() {
    if (_isDisposed) return;
    _onlinePlayers.clear();
    notifyListeners();
  }
  
  /// 开始位置同步（定期发送当前玩家位置）
  void startPositionSync(Function(double x, double y) onSendPosition) {
    _positionSyncTimer?.cancel();
    _positionSyncTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_currentMapState != null) {
        final pos = _currentMapState!.playerPosition;
        onSendPosition(pos.x, pos.y);
      }
    });
  }
  
  /// 停止位置同步
  void stopPositionSync() {
    _positionSyncTimer?.cancel();
    _positionSyncTimer = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stopAllTimers();
    super.dispose();
  }
}
