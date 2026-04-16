import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../models/map_area.dart';
import '../models/online_player.dart';
import '../models/player.dart';
import '../models/battle.dart';
import 'battle_service.dart';

class MapService extends ChangeNotifier {
  MapState? _currentMapState;
  Timer? _enemySpawnTimer;
  Timer? _enemyRespawnTimer;
  final BattleService _battleService;
  final Random _random = Random();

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

  // 敌人移动相关
  Timer? _enemyMoveTimer;
  Timer? _enemySmoothMoveTimer;
  Map<String, MapPosition> _enemyTargets = {}; // 存储每个敌人的目标位置

  // 战斗状态管理
  bool _isInBattle = false;
  List<MapEnemy> _battleEnemies = [];
  Timer? _battleTimer;
  double _escapeRange = 300.0;
  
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
    notifyListeners();
    debugPrint('🗺️ 离开地图区域');
  }

  // 移动玩家位置
  void movePlayer(MapPosition newPosition, {bool isManual = false, int playerLevel = 1}) {
    if (_currentMapState == null) return;

    final area = _getCurrentArea();
    if (area == null) return;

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
    _checkForBattleTrigger(area, playerLevel: playerLevel);

    notifyListeners();
  }

  // 开始自动探索
  void startAutoExplore() {
    if (_currentMapState == null || _isAutoExploring) return;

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
    notifyListeners();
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

    final nearbyEnemies = _currentMapState!.enemies.where((enemy) {
      if (!enemy.isAlive) return false;
      final distance = _currentMapState!.playerPosition.distanceTo(enemy.position);
      final battleRange = _calculateBattleRange(playerLevel, enemy.level);
      return distance <= battleRange;
    }).toList();

    if (nearbyEnemies.isNotEmpty) {
      // 需要Player对象来开始战斗
      // 使用 addPostFrameCallback 避免在构建阶段触发战斗
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onBattleStartRequested?.call(nearbyEnemies);
      });
    }
  }

  // 开始战斗 - 现在使用BattleService进行统一战斗
  void _startBattle(List<MapEnemy> enemies, Player player) {
    _isInBattle = true;
    _battleEnemies = enemies;
    _currentBattleEnemyIds = enemies.map((e) => e.enemyId).toList();
    
    // 停止自动探索
    stopAutoExplore();
    
    // 设置BattleService回调（将BattleService事件转发到MapService回调）
    _battleService.onPlayerAction = (action) {
      if (action.type == BattleActionType.attack || action.type == BattleActionType.skill) {
        onPlayerAttack?.call();
        
        // 更新敌人血量显示（从BattleService同步）
        if (_currentBattle != null) {
          _syncEnemyHealthFromBattle();
        }
      }
    };
    
    _battleService.onEnemyAction = (action) {
      if (action.type == BattleActionType.attack || action.type == BattleActionType.skill) {
        final enemyId = action.targetId;
        if (enemyId != null) {
          onEnemyAttack?.call(enemyId);
        }
        
        // 玩家受伤 - 通过回调通知GameProvider
        if (action.damage != null && action.damage! > 0) {
          onPlayerTakeDamage?.call(action.damage!.toDouble());
        }
      }
    };
    
    // 设置战斗日志回调
    _battleService.onBattleLog = (log) {
      onBattleLog?.call(log);
    };
    
    _battleService.onBattleEnd = (battleData) {
      _handleBattleEnd(battleData);
    };
    
    // 使用BattleService开始战斗
    _battleService.startBattle(player, _currentBattleEnemyIds);
    
    // 启动战斗回合定时器（100ms tick，支持攻速系统）
    _battleTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _processBattleTurn(player);
    });
    
    notifyListeners();
    debugPrint('⚔️ 开始战斗（统一战斗系统），敌人数量: ${enemies.length}');
  }
  
  // 公共方法：外部通过回调传入Player后开始战斗
  void startBattleWithPlayer(List<MapEnemy> enemies, Player player) {
    _startBattle(enemies, player);
  }
  
  // 从BattleService同步敌人血量到MapEnemy显示
  void _syncEnemyHealthFromBattle() {
    if (_battleService.currentBattle == null) return;
    
    final battleEnemies = _battleService.currentBattle!.enemies;
    for (final battleEnemy in battleEnemies) {
      final mapEnemyIndex = _battleEnemies.indexWhere((e) => e.enemyId == battleEnemy.id);
      if (mapEnemyIndex != -1) {
        _battleEnemies[mapEnemyIndex] = _battleEnemies[mapEnemyIndex].copyWith(
          currentHealth: battleEnemy.currentHealth.toDouble(),
        );
        
        // 同步到地图状态
        final updatedEnemies = _currentMapState!.enemies.map((e) {
          if (e.id == _battleEnemies[mapEnemyIndex].id) {
            return e.copyWith(currentHealth: battleEnemy.currentHealth.toDouble());
          }
          return e;
        }).toList();
        
        _currentMapState = _currentMapState!.copyWith(
          enemies: updatedEnemies,
          lastUpdate: DateTime.now(),
        );
      }
    }
    notifyListeners();
  }
  
  // 获取当前BattleData（用于UI访问战斗状态）
  BattleData? get _currentBattle => _battleService.currentBattle;

  // 检查战斗结束条件
  void _checkBattleEnd() {
    if (!_isInBattle || _currentMapState == null) return;

    // 战斗结束（胜利/失败）现在由BattleService回调处理
    // 这里只处理逃跑条件 - 玩家距离所有敌人都超过逃跑范围
    final playerPos = _currentMapState!.playerPosition;
    // 逃跑范围也要根据地图缩放调整
    final adjustedEscapeRange = _escapeRange * _mapScale;
    final canEscape = _battleEnemies.every((enemy) {
      final distance = playerPos.distanceTo(enemy.position);
      return distance > adjustedEscapeRange;
    });

    if (canEscape) {
      // 逃跑成功 - 通知BattleService
      if (_battleService.currentBattle != null) {
        _battleService.currentBattle!.state = BattleState.escaped;
      }
      _handleBattleEnd(_battleService.currentBattle!);
    }
  }

  // 处理BattleService的战斗结束回调
  void _handleBattleEnd(BattleData battleData) {
    final victory = battleData.state == BattleState.victory;
    
    _isInBattle = false;
    _battleTimer?.cancel();
    _battleTimer = null;
    
    if (victory) {
      // 将战斗敌人标记为死亡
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
      
      // 使用BattleService的掉落和奖励（已包含材料掉落）
      if (battleData.result != null) {
        _grantBattleRewardsFromResult(battleData.result!);
      }
      
      debugPrint('🎉 战斗胜利！(统一战斗系统)');
    } else if (battleData.state == BattleState.escaped) {
      debugPrint('🏃 逃跑成功！');
    } else if (battleData.state == BattleState.defeat) {
      debugPrint('💀 战斗失败...');
    }
    
    _battleEnemies.clear();
    _currentBattleEnemyIds.clear();
    
    // 清除BattleService回调
    _battleService.onPlayerAction = null;
    _battleService.onEnemyAction = null;
    _battleService.onBattleEnd = null;
    _battleService.clearBattle();
    
    // 战斗结束后重新启动自动探索
    if (!_isAutoExploring) {
      startAutoExplore();
    }
    
    notifyListeners();
  }
  
  // 从BattleService的战斗结果发放奖励（统一掉落系统）
  void _grantBattleRewardsFromResult(BattleResult result) {
    // 经验值和灵石通过回调通知UI显示
    if (result.expGained > 0 || result.spiritStonesGained > 0) {
      onRewardGained?.call(result.expGained, result.spiritStonesGained);
    }
    
    // 掉落物品（装备等）
    for (final itemName in result.itemsDropped) {
      onMaterialDrop?.call(itemName, 1);
    }
    
    // 材料掉落（从BattleService materialsDropped）
    for (final entry in result.materialsDropped.entries) {
      onMaterialDrop?.call(entry.key, entry.value);
    }
  }

  // 处理战斗回合 - 使用攻速系统的连续战斗
  // 每100ms检查一次，根据攻速决定是否执行攻击
  void _processBattleTurn(Player player) {
    if (!_isInBattle || _currentMapState == null) {
      debugPrint('❌ _processBattleTurn: 不在战斗中或地图状态为空');
      return;
    }
    
    if (_battleService.currentBattle != null) {
      final battle = _battleService.currentBattle!;
      debugPrint('⚡ _processBattleTurn: player.alive=${player.isAlive}, enemies=${battle.aliveEnemies.length}');
      
      // ===== 玩家攻击（基于攻速） =====
      final canAttack = _battleService.canPlayerAttack();
      debugPrint('⚡ _processBattleTurn: canPlayerAttack=$canAttack');
      if (player.isAlive && canAttack) {
        // 找到最近的活着的敌人
        final aliveEnemies = battle.aliveEnemies;
        debugPrint('⚡ _processBattleTurn: aliveEnemies=${aliveEnemies.length}');
        if (aliveEnemies.isNotEmpty) {
          final target = aliveEnemies.first;
          debugPrint('🗡️ _processBattleTurn: 玩家攻击 ${target.name}');
          _battleService.executePlayerAction(BattleAction.attack(target.id));
        }
      }
      
      // ===== 敌人攻击（基于各自攻速） =====
      for (final enemy in battle.aliveEnemies) {
        if (_battleService.canEnemyAttack(enemy.id)) {
          // 敌人执行攻击
          _battleService.executeEnemyAction(enemy.id);
        }
      }
      
      // 检查战斗结束（由BattleService回调处理）
      if (battle.isBattleOver) {
        _checkBattleEnd();
      }
      
      // 同步敌人血量显示
      _syncEnemyHealthFromBattle();
    }
  }
  
  // 玩家攻击和敌人攻击现在由BattleService处理
  // _playerAttack() 和 _enemiesAttackPlayer() 已移除 - 使用BattleService的统一战斗逻辑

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

    // 创建对应的战斗敌人
    final battleEnemies = _battleService.getEnemiesByArea(area.id);
    final battleEnemy = battleEnemies.isNotEmpty 
        ? battleEnemies[_random.nextInt(battleEnemies.length)]
        : null;

    // 根据等级计算血量：基础50 + 等级*20
    final maxHealth = 50.0 + level * 20.0;
    
    return MapEnemy(
      id: 'map_enemy_${area.id}_$index',
      enemyId: battleEnemy?.id ?? 'default_enemy',
      position: position,
      level: level,
      type: enemyType,
      isAlive: true,
      currentHealth: maxHealth,
      maxHealth: maxHealth,
    );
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
    if (_currentMapState == null) return;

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
    if (_currentMapState == null) return;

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
    if (_currentMapState == null || _enemyTargets.isEmpty) return;
    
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
    _onlinePlayers[player.playerId] = player;
    notifyListeners();
  }
  
  /// 移除在线玩家
  void removeOnlinePlayer(String playerId) {
    _onlinePlayers.remove(playerId);
    notifyListeners();
  }
  
  /// 更新玩家位置
  void updatePlayerPosition(String playerId, double x, double y) {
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
    _stopAllTimers();
    super.dispose();
  }
}
