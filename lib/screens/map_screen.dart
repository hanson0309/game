import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/map_area.dart';
import '../models/online_player.dart';
import '../services/map_service.dart';
import '../services/socket_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late AnimationController _playerAnimationController;
  late AnimationController _enemyAnimationController;
  late Animation<double> _playerPulseAnimation;
  late TransformationController _transformationController;
  
  // 战斗动画控制器
  late AnimationController _battleAnimationController;
  late Animation<double> _playerAttackAnimation;
  late Animation<double> _enemyAttackAnimation;
  
  bool _showAreaSelection = false; // 默认直接进入地图，不显示选择界面
  Timer? _autoResumeTimer; // 自动恢复巡逻定时器
  bool _hasInitialCentered = false; // 是否已经初始居中
  
  // 缓存服务引用，避免在 dispose 中访问 context
  SocketService? _cachedSocketService;
  MapService? _cachedMapService;
  
  // 战斗动画状态
  bool _isPlayerAttacking = false;
  Map<String, bool> _attackingEnemies = {}; // 记录哪些敌人正在攻击
  
  // 战斗日志
  final List<String> _battleLogs = []; // 战斗日志列表
  final int _maxBattleLogs = 50; // 最大日志数量
  bool _wasInBattle = false; // 用于检测战斗状态变化
  
  // 飞剑特效列表
  final List<Widget> _swordEffects = [];
  
  // 奖励漂浮动画
  late AnimationController _expFloatController;
  late Animation<double> _expFloatAnimation;
  late Animation<double> _expFadeAnimation;
  String _floatingExpText = '';
  bool _showFloatingExp = false;
  
  late AnimationController _stoneFloatController;
  late Animation<double> _stoneFloatAnimation;
  late Animation<double> _stoneFadeAnimation;
  String _floatingStoneText = '';
  bool _showFloatingStone = false;
  
  late AnimationController _materialFloatController;
  late Animation<double> _materialFloatAnimation;
  late Animation<double> _materialFadeAnimation;
  String _floatingMaterialText = '';
  bool _showFloatingMaterial = false;
  
  // 地图尺寸倍数（比屏幕大多少倍）
  static const double _mapSizeMultiplier = 3.0;

  @override
  void initState() {
    super.initState();

    _transformationController = TransformationController();

    _playerAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _enemyAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _playerPulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _playerAnimationController, curve: Curves.easeInOut),
    );

    // 初始化战斗动画控制器
    _battleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _playerAttackAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _battleAnimationController, curve: Curves.elasticOut),
    );

    _enemyAttackAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _battleAnimationController, curve: Curves.easeOut),
    );

    // 初始化经验漂浮动画控制器
    _expFloatController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _expFloatAnimation = Tween<double>(begin: 0, end: -60).animate(
      CurvedAnimation(parent: _expFloatController, curve: Curves.easeOut),
    );

    _expFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _expFloatController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    // 初始化灵石漂浮动画控制器
    _stoneFloatController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _stoneFloatAnimation = Tween<double>(begin: 0, end: -60).animate(
      CurvedAnimation(parent: _stoneFloatController, curve: Curves.easeOut),
    );

    _stoneFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _stoneFloatController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    // 初始化材料漂浮动画控制器
    _materialFloatController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _materialFloatAnimation = Tween<double>(begin: 0, end: -60).animate(
      CurvedAnimation(parent: _materialFloatController, curve: Curves.easeOut),
    );

    _materialFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _materialFloatController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    // 设置玩家受伤回调
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupMapServiceCallbacks();

      final mapService = Provider.of<MapService>(context, listen: false);

      // 自动进入默认地图区域（新手森林）
      if (mapService.currentMapState == null) {
        mapService.enterArea('newbie_forest');
      }

      // 🆕 延迟初始化多人功能，等待Socket连接
      debugPrint('🔍 准备初始化多人功能...');
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          _initMultiplayer();
        }
      });
    });
  }

  // 设置MapService回调（每次进入地图时都需要调用）
  void _setupMapServiceCallbacks() {
    final mapService = Provider.of<MapService>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    debugPrint('🔧 设置MapService回调');

    mapService.onPlayerTakeDamage = gameProvider.playerTakeDamage;

    // 设置战斗开始回调（将Player传递给MapService以启动统一战斗）
    mapService.onBattleStartRequested = (enemies) {
      debugPrint('🎯 map_screen: onBattleStartRequested 回调被触发，敌人数量: ${enemies.length}');
      if (gameProvider.player != null) {
        debugPrint('🎯 map_screen: 玩家存在，调用 startBattleWithPlayer');
        mapService.startBattleWithPlayer(enemies, gameProvider.player!);
      } else {
        debugPrint('❌ map_screen: 玩家不存在！');
      }
    };

    // 设置战斗动画回调
    mapService.onPlayerAttack = _triggerPlayerAttackAnimation;
    mapService.onEnemyAttack = _triggerEnemyAttackAnimation;

    // 设置战斗日志回调
    mapService.onBattleLog = (log) {
      debugPrint('📝 [战斗日志] $log');
      _addBattleLog(log);
    };

    // 设置材料掉落回调
    mapService.onMaterialDrop = _showMaterialDrop;

    // 设置奖励获得回调（用于漂浮动画）
    mapService.onRewardGained = _showRewardFloatingText;

    // 🆕 设置玩家位置变化回调（用于多人同步）
    mapService.onPlayerPositionChanged = _syncPlayerPosition;

    // 设置屏幕信息用于自适应攻击距离
    final screenSize = MediaQuery.of(context).size;
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    mapService.setScreenInfo(screenSize.width, screenSize.height, devicePixelRatio);
  }
  
  /// 初始化多人功能
  void _initMultiplayer({int retryCount = 0}) {
    debugPrint('🔍 _initMultiplayer 方法被调用 (尝试 ${retryCount + 1}/5)');
    try {
      final socketService = Provider.of<SocketService>(context, listen: false);
      final mapService = Provider.of<MapService>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      
      debugPrint('🔍 Socket连接状态: ${socketService.isConnected}');
      
      if (!socketService.isConnected) {
        debugPrint('⚠️ Socket未连接');
        // 如果还有重试次数，3秒后重试（增加到5次重试）
        if (retryCount < 4 && mounted) {
          debugPrint('🔄 将在3秒后重试...');
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              _initMultiplayer(retryCount: retryCount + 1);
            }
          });
        } else {
          debugPrint('❌ 已达到最大重试次数，跳过多人功能');
        }
        return;
      }
      
      // 生成地图ID
      final mapId = 'map_default';
      mapService.setCurrentMapId(mapId);
      
      // 监听其他玩家加入
      socketService.onPlayerJoinedMap = (data) {
        debugPrint('👥 玩家加入: ${data['playerName']}');
        mapService.updateOnlinePlayer(OnlinePlayer.fromJson(data));
        //debugPrint('📊 当前在线玩家数: ${mapService.onlinePlayers.length}');
      };
      
      // 监听其他玩家离开
      socketService.onPlayerLeftMap = (data) {
        debugPrint('👋 玩家离开: ${data['playerName']}');
        mapService.removeOnlinePlayer(data['playerId']);
      };
      
      // 监听其他玩家移动
      socketService.onPlayerMoved = (data) {
        //debugPrint('📍 收到玩家移动: ${data['playerName']}, playerId=${data['playerId']}');
        final pos = data['position'];
        final x = (pos['x'] as num).toDouble();
        final y = (pos['y'] as num).toDouble();
        //debugPrint('   位置: ($x, $y)');
        mapService.updatePlayerPosition(
          data['playerId'],
          x,
          y,
        );
        //debugPrint('📊 当前在线玩家数: ${mapService.onlinePlayers.length}');
      };
      
      // 🆕 监听地图中已有的玩家列表
      socketService.onMapPlayers = (data) {
        debugPrint('📋 收到地图玩家列表: ${data['players']}');
        final players = data['players'] as List;
        for (final playerData in players) {
          debugPrint('   添加玩家: ${playerData['playerName']} at ${playerData['position']}');
          mapService.updateOnlinePlayer(OnlinePlayer.fromJson(playerData));
        }
        //debugPrint('📊 当前在线玩家数: ${mapService.onlinePlayers.length}');
      };
      
      // 加入地图房间
      final playerId = gameProvider.player?.name ?? 'unknown';
      final playerName = gameProvider.player?.name ?? '未知玩家';
      final playerLevel = gameProvider.player?.level ?? 1; // 🆕 获取玩家等级
      final currentPos = mapService.currentMapState?.playerPosition ?? MapPosition(x: 0, y: 0);
      socketService.joinMap(
        mapId,
        playerId,
        playerName,
        {'x': currentPos.x, 'y': currentPos.y},
        playerLevel, // 🆕 传入等级
      );
      
      debugPrint('✅ 多人功能已启用');
    } catch (e) {
      debugPrint('❌ 多人功能初始化失败: $e');
    }
  }

  // 让地图跟随玩家移动
  void _centerMapOnPlayer(MapPosition playerPosition, MapArea area) {
    final screenSize = MediaQuery.of(context).size;
    final mapWidth = screenSize.width * _mapSizeMultiplier;
    final mapHeight = (screenSize.height - 200) * _mapSizeMultiplier;
    
    // 计算玩家在地图上的像素位置
    final playerX = (playerPosition.x / area.width) * mapWidth;
    final playerY = (playerPosition.y / area.height) * mapHeight;
    
    // 计算需要的平移量，让玩家位于屏幕中心
    final translateX = screenSize.width / 2 - playerX;
    final translateY = (screenSize.height - 200) / 2 - playerY;
    
    // 创建变换矩阵
    final matrix = Matrix4.identity()
      ..translate(translateX, translateY);
    
    _transformationController.value = matrix;
  }

  // 添加战斗日志
  void _addBattleLog(String log) {
    if (mounted) {
      setState(() {
        _battleLogs.add('[${DateTime.now().toString().substring(11, 19)}] $log');
        // 限制日志数量，避免内存无限增长
        if (_battleLogs.length > _maxBattleLogs) {
          _battleLogs.removeAt(0);
        }
      });
    }
  }
  
  // 清除战斗日志
  void _clearBattleLogs() {
    if (mounted) {
      setState(() {
        _battleLogs.clear();
      });
    }
  }

  // 触发玩家攻击动画
  void _triggerPlayerAttackAnimation() {
    if (mounted) {
      setState(() {
        _isPlayerAttacking = true;
      });
      
      // 触发飞剑特效
      _triggerSwordEffect();
      
      _battleAnimationController.forward().then((_) {
        _battleAnimationController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _isPlayerAttacking = false;
            });
          }
        });
      });
    }
  }
  
  // 触发飞剑特效
  void _triggerSwordEffect() {
    final mapService = Provider.of<MapService>(context, listen: false);
    final mapState = mapService.currentMapState;
    if (mapState == null) return;
    
    final area = MapArea.predefinedAreas.firstWhere(
      (a) => a.id == mapState.currentAreaId
    );
    final screenSize = MediaQuery.of(context).size;
    final mapWidth = screenSize.width * _mapSizeMultiplier;
    final mapHeight = (screenSize.height - 200) * _mapSizeMultiplier;
    
    // 获取玩家位置（屏幕坐标）- 这是圆圈的中心点
    final playerPos = mapState.playerPosition;
    final playerCenterX = (playerPos.x / area.width) * mapWidth;
    final playerCenterY = (playerPos.y / area.height) * mapHeight;
    
    // 找到最近的敌人
    MapEnemy? nearestEnemy;
    double minDistance = double.infinity;
    
    for (final enemy in mapState.enemies.where((e) => e.isAlive)) {
      final dx = enemy.position.x - playerPos.x;
      final dy = enemy.position.y - playerPos.y;
      final distance = dx * dx + dy * dy;
      
      if (distance < minDistance) {
        minDistance = distance;
        nearestEnemy = enemy;
      }
    }
    
    if (nearestEnemy != null) {
      // 计算敌人位置（屏幕坐标）
      final enemyX = (nearestEnemy.position.x / area.width) * mapWidth;
      final enemyY = (nearestEnemy.position.y / area.height) * mapHeight;
      
      // 获取当前地图缩放比例
      final currentScale = _transformationController.value.getMaxScaleOnAxis();

      // 创建飞剑特效 - 暂时禁用
      // TODO: 重新实现战斗特效
      /*
      setState(() {
        _swordEffects.add(
          FlyingSwordEffect(
            key: UniqueKey(),
            startPosition: Offset(playerCenterX, playerCenterY),
            endPosition: Offset(enemyX, enemyY),
            mapScale: currentScale,
            onComplete: () {
              if (mounted && _swordEffects.isNotEmpty) {
                setState(() {
                  _swordEffects.removeAt(0);
                });
              }
            },
          ),
        );
      });
      */
    }
  }

  // 触发敌人攻击动画
  void _triggerEnemyAttackAnimation(String enemyId) {
    if (mounted) {
      setState(() {
        _attackingEnemies[enemyId] = true;
      });
      _battleAnimationController.forward().then((_) {
        _battleAnimationController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _attackingEnemies[enemyId] = false;
            });
          }
        });
      });
    }
  }

  // 显示材料掉落
  void _showMaterialDrop(String materialName, int quantity) async {
    if (!mounted) return;
    
    // 添加到背包
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.addItemToInventory(materialName, quantity);
    
    setState(() {
      _floatingMaterialText = '+$quantity $materialName';
      _showFloatingMaterial = true;
    });
    
    _materialFloatController.reset();
    _materialFloatController.forward();
    
    // 等待动画完成后隐藏
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() {
        _showFloatingMaterial = false;
      });
    }
  }

  // 显示奖励漂浮文字
  void _showRewardFloatingText(int exp, int spiritStones) async {
    if (!mounted) return;
    
    // 同时给玩家添加经验和灵石
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.player?.addExp(exp);
    gameProvider.player?.spiritStones += spiritStones;
    await gameProvider.saveGameData();
    
    // 先显示经验
    setState(() {
      _floatingExpText = '+$exp EXP';
      _showFloatingExp = true;
    });
    
    _expFloatController.reset();
    _expFloatController.forward();
    
    // 延迟500ms后显示灵石
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (mounted) {
      setState(() {
        _floatingStoneText = '+$spiritStones 灵石';
        _showFloatingStone = true;
      });
      
      _stoneFloatController.reset();
      _stoneFloatController.forward();
    }
    
    // 等待动画完成后隐藏
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() {
        _showFloatingExp = false;
        _showFloatingStone = false;
      });
    }
  }

  @override
  void dispose() {
    // 清理多人功能 - 使用缓存的服务引用
    try {
      if (_cachedSocketService != null && _cachedMapService != null) {
        // 停止位置同步
        _cachedMapService!.stopPositionSync();
        
        if (_cachedMapService!.currentMapId != null) {
          _cachedSocketService!.leaveMap(_cachedMapService!.currentMapId!);
        }
        _cachedMapService!.clearOnlinePlayers();
        
        // 清除事件监听
        _cachedSocketService!.onPlayerJoinedMap = null;
        _cachedSocketService!.onPlayerLeftMap = null;
        _cachedSocketService!.onPlayerMoved = null;

        // 离开地图区域并清理地图相关回调，防止后台继续战斗扣血
        _cachedMapService!.exitArea();
        _cachedMapService!.onPlayerTakeDamage = null;
        _cachedMapService!.onPlayerAttack = null;
        _cachedMapService!.onEnemyAttack = null;
        _cachedMapService!.onMaterialDrop = null;
        _cachedMapService!.onRewardGained = null;
        _cachedMapService!.onPlayerPositionChanged = null;
      }
    } catch (e) {
      debugPrint('清理多人功能失败: $e');
    }
    
    _autoResumeTimer?.cancel();
    _transformationController.dispose();
    _playerAnimationController.dispose();
    _enemyAnimationController.dispose();
    _battleAnimationController.dispose();
    _expFloatController.dispose();
    _stoneFloatController.dispose();
    _materialFloatController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    // 缓存服务引用供 dispose 使用
    _cachedSocketService ??= Provider.of<SocketService>(context, listen: false);
    _cachedMapService ??= Provider.of<MapService>(context, listen: false);
    
    return SwipeBackScaffold(
      body: Consumer<MapService>(
        builder: (context, mapService, child) {
          // 检测战斗状态变化，进入新战斗时清除旧日志（延迟到构建完成后执行）
          if (mapService.isInBattle && !_wasInBattle) {
            // 新战斗开始，使用 addPostFrameCallback 避免在构建阶段调用 setState
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _clearBattleLogs();
            });
          }
          _wasInBattle = mapService.isInBattle;
          
          if (_showAreaSelection || mapService.currentMapState == null) {
            return _buildAreaSelection(mapService);
          }
          
          // 进入地图时自动居中到玩家位置（只执行一次）
          if (!_hasInitialCentered) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mapService.currentMapState != null && !_hasInitialCentered) {
                final area = MapArea.predefinedAreas.firstWhere(
                  (a) => a.id == mapService.currentMapState!.currentAreaId
                );
                _centerMapOnPlayer(mapService.currentMapState!.playerPosition, area);
                _hasInitialCentered = true;
              }
            });
          }
          
          return _buildMapView(mapService);
        },
      ),
    );
  }

  // 构建区域选择界面
  Widget _buildAreaSelection(MapService mapService) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1B5E20),
            Color(0xFF2E7D32),
            Color(0xFF388E3C),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              '选择探索区域',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: MapArea.predefinedAreas.length,
                itemBuilder: (context, index) {
                  final area = MapArea.predefinedAreas[index];
                  return _buildAreaCard(area, mapService);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建区域卡片
  Widget _buildAreaCard(MapArea area, MapService mapService) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      child: InkWell(
        onTap: () {
          setState(() {
            _showAreaSelection = false;
            _hasInitialCentered = false; // 重置居中标志，新地图需要重新居中
          });
          _setupMapServiceCallbacks(); // 重新设置回调
          mapService.enterArea(area.id);
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getAreaIcon(area.id),
                    size: 32,
                    color: _getAreaColor(area.id),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          area.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          area.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildInfoChip('等级', '${area.minEnemyLevel}-${area.maxEnemyLevel}', Colors.orange),
                  const SizedBox(width: 8),
                  _buildInfoChip('敌人', '最多${area.maxEnemyCount}个', Colors.red),
                  const SizedBox(width: 8),
                  _buildInfoChip('范围', '${area.enemyDetectionRange.toInt()}m', Colors.blue),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 构建信息标签
  Widget _buildInfoChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 构建地图视图
  Widget _buildMapView(MapService mapService) {
    // debugPrint('🗺️ 构建地图视图，在线玩家数: ${mapService.onlinePlayers.length}'); // 已注释：减少日志输出
    final mapState = mapService.currentMapState!;
    final area = MapArea.predefinedAreas.firstWhere((a) => a.id == mapState.currentAreaId);
    final screenSize = MediaQuery.of(context).size;
    
    // 计算实际地图尺寸
    final mapWidth = screenSize.width * _mapSizeMultiplier;
    final mapHeight = (screenSize.height - 200) * _mapSizeMultiplier; // 减去状态面板高度

    return Stack(
      children: [
        // 可交互的地图视图（禁用缩放，只允许平移）
        InteractiveViewer(
          transformationController: _transformationController,
          boundaryMargin: const EdgeInsets.all(20),
          minScale: 1.0,  // 固定缩放比例
          maxScale: 1.0,  // 固定缩放比例
          constrained: false,
          panEnabled: true,  // 允许平移
          scaleEnabled: false,  // 禁用缩放
          child: Container(
            width: mapWidth,
            height: mapHeight,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/map/map.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                // 地图背景网格
                _buildMapGrid(area, mapWidth, mapHeight),
                
                // 地图内容
                GestureDetector(
                  onTapDown: (details) {
                    if (!mapService.isAutoExploring) {
                      _handleMapTap(details, area, mapService, mapWidth, mapHeight);
                    }
                  },
                  child: Container(
                    width: mapWidth,
                    height: mapHeight,
                    child: Stack(
                      children: [
                        // 敌人
                        ...mapState.enemies.where((e) => e.isAlive).map((enemy) {
                          return _buildEnemyMarker(enemy, area, mapWidth, mapHeight);
                        }).toList(),
                        
                        // 🆕 其他在线玩家
                        ...mapService.onlinePlayers.map((player) {
                          // debugPrint('🎨 绘制在线玩家: ${player.playerName} at (${player.x}, ${player.y})'); // 已注释：减少日志输出
                          return _buildOnlinePlayerMarker(player, area, mapWidth, mapHeight);
                        }).toList(),
                        
                        // 玩家
                        _buildPlayerMarker(mapState.playerPosition, area, mapWidth, mapHeight),
                        
                        // 飞剑特效
                        ..._swordEffects,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // 换地图按钮
        Positioned(
          right: 20,
          top: 100,
          child: FloatingActionButton.small(
            heroTag: 'map_area_button',
            onPressed: () {
              setState(() {
                _showAreaSelection = true;
                _hasInitialCentered = false; // 重置居中标志
              });
              mapService.exitArea();
            },
            backgroundColor: Colors.green.withOpacity(0.8),
            child: const Icon(Icons.map, color: Colors.white),
          ),
        ),
        
        // 居中按钮
        Positioned(
          right: 20,
          top: 160,
          child: FloatingActionButton.small(
            heroTag: 'map_center_button',
            onPressed: () => _centerMapOnPlayer(mapState.playerPosition, area),
            backgroundColor: Colors.blue.withOpacity(0.8),
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ),
        
        // 方向轮盘
        _buildDirectionPad(mapService, area),
        
        // 经验漂浮文字
        if (_showFloatingExp)
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height * 0.35,
            child: AnimatedBuilder(
              animation: _expFloatController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _expFloatAnimation.value),
                  child: Opacity(
                    opacity: _expFadeAnimation.value,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color.fromARGB(255, 123, 120, 112).withOpacity(0.6),
                              const Color.fromARGB(255, 86, 84, 81).withOpacity(0.6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          _floatingExpText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                offset: Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        
        // 灵石漂浮文字
        if (_showFloatingStone)
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height * 0.4,
            child: AnimatedBuilder(
              animation: _stoneFloatController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _stoneFloatAnimation.value),
                  child: Opacity(
                    opacity: _stoneFadeAnimation.value,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.withOpacity(0.6),
                              Colors.orange.withOpacity(0.6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          _floatingStoneText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                offset: Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        
        // 材料掉落漂浮文字
        if (_showFloatingMaterial)
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height * 0.45,
            child: AnimatedBuilder(
              animation: _materialFloatController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _materialFloatAnimation.value),
                  child: Opacity(
                    opacity: _materialFadeAnimation.value,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.green.withOpacity(0.6),
                              Colors.teal.withOpacity(0.6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          _floatingMaterialText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                offset: Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // 战斗日志面板（战斗时显示）
          if (mapService.isInBattle && _battleLogs.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 120, // 在底部控制按钮上方
              child: _buildBattleLogPanel(),
            ),
      ],
    );
  }

  // 构建战斗日志面板
  Widget _buildBattleLogPanel() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.amber.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '战斗日志',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: _clearBattleLogs,
                  child: const Icon(
                    Icons.clear_all,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
          // 日志列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              reverse: true, // 最新的在底部
              itemCount: _battleLogs.length,
              itemBuilder: (context, index) {
                final log = _battleLogs[_battleLogs.length - 1 - index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    log,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 构建地图网格
  Widget _buildMapGrid(MapArea area, double mapWidth, double mapHeight) {
    return CustomPaint(
      size: Size(mapWidth, mapHeight),
      painter: MapGridPainter(area),
    );
  }

  // 构建玩家标记
  Widget _buildPlayerMarker(MapPosition position, MapArea area, double mapWidth, double mapHeight) {
    final x = (position.x / area.width) * mapWidth;
    final y = (position.y / area.height) * mapHeight;

    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        final healthPercent = player != null ? player.currentHealth / player.actualMaxHealth : 1.0;
        
        // 根据玩家等级计算大小（基础80，每级增加8，最大200）
        final playerLevel = player?.level ?? 1;
        final levelSizeMultiplier = (playerLevel * 8).clamp(0, 120);
        final playerContainerSize = (80 + levelSizeMultiplier).toDouble();
        final playerBloodBarWidth = playerContainerSize;
        final playerOffsetX = playerContainerSize / 2;
        final playerOffsetY = playerContainerSize + 16; // 血条高度预留
        
        return Positioned(
          left: x - playerOffsetX,
          top: y - playerOffsetY, // 向上移动以留出血条空间
          child: AnimatedBuilder(
            animation: Listenable.merge([_playerPulseAnimation, _playerAttackAnimation]),
            builder: (context, child) {
              // 获取当前地图缩放比例
              final currentScale = _transformationController.value.getMaxScaleOnAxis();
              // 计算补偿后的缩放值，让图标保持固定大小
              var compensatedScale = _playerPulseAnimation.value / currentScale;
              
              // 如果玩家正在攻击，应用攻击动画
              if (_isPlayerAttacking) {
                compensatedScale *= _playerAttackAnimation.value;
              }
              
              return Transform.scale(
                scale: compensatedScale,
                child: Column(
                  children: [
                    // 血条
                    Container(
                      width: playerBloodBarWidth,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: healthPercent,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // 玩家图片（带圆形边框）
                    Container(
                      width: playerContainerSize,
                      height: playerContainerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.withOpacity(0.2), // 添加淡蓝色背景
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/characters/map_character/character1.png',
                          fit: BoxFit.contain, // 改为contain，完整显示图片
                          filterQuality: FilterQuality.high,
                          isAntiAlias: true,
                          errorBuilder: (context, error, stackTrace) {
                            // 如果图片加载失败，显示默认图标
                            return Icon(
                              Icons.person,
                              color: Colors.white,
                              size: playerContainerSize * 0.7,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // 🆕 构建其他在线玩家标记
  Widget _buildOnlinePlayerMarker(OnlinePlayer player, MapArea area, double mapWidth, double mapHeight) {
    final x = (player.x / area.width) * mapWidth;
    final y = (player.y / area.height) * mapHeight;
    
    // 🆕 根据等级计算大小（和敌人一样的算法）
    final playerLevel = player.level;
    final levelSizeMultiplier = (playerLevel * 8).clamp(0, 120);
    final playerSize = (80 + levelSizeMultiplier).toDouble();
    final offsetX = playerSize / 2;
    final offsetY = playerSize + 20; // 留出名字空间
    
    return Positioned(
      left: x - offsetX,
      top: y - offsetY,
      child: AnimatedBuilder(
        animation: _playerPulseAnimation, // 🆕 使用呼吸动画
        builder: (context, child) {
          // 获取当前地图缩放比例
          final currentScale = _transformationController.value.getMaxScaleOnAxis();
          // 计算补偿后的缩放值，让图标保持固定大小
          final compensatedScale = _playerPulseAnimation.value / currentScale;
          
          return Transform.scale(
            scale: compensatedScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 玩家名字
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    player.playerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // 玩家图标
                Container(
                  width: playerSize,
                  height: playerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.purple.withOpacity(0.2),
                    border: Border.all(color: Colors.purple, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/characters/map_character/character1.png',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.person, color: Colors.purple, size: 40);
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 构建敌人标记
  Widget _buildEnemyMarker(MapEnemy enemy, MapArea area, double mapWidth, double mapHeight) {
    final x = (enemy.position.x / area.width) * mapWidth;
    final y = (enemy.position.y / area.height) * mapHeight;
    final healthPercent = enemy.maxHealth > 0 ? enemy.currentHealth / enemy.maxHealth : 1.0;
    
    // 根据敌人等级计算大小（基础80，每级增加8，最大200）- 和玩家一样
    final enemyLevel = enemy.level;
    final levelSizeMultiplier = (enemyLevel * 8).clamp(0, 120);
    final containerSize = (80 + levelSizeMultiplier).toDouble();
    final bloodBarWidth = containerSize;
    final offsetX = containerSize / 2;
    final offsetY = containerSize + 16; // 血条高度预留（和玩家一样）

    return Positioned(
      left: x - offsetX,
      top: y - offsetY, // 向上移动以留出血条空间
      child: AnimatedBuilder(
        animation: Listenable.merge([_enemyAnimationController, _enemyAttackAnimation]),
        builder: (context, child) {
          // 获取当前地图缩放比例
          final currentScale = _transformationController.value.getMaxScaleOnAxis();
          // 计算基础缩放值（呼吸动画）
          var baseScale = 0.8 + _enemyAnimationController.value * 0.2;
          
          // 如果敌人正在攻击，应用攻击动画
          if (_attackingEnemies[enemy.id] == true) {
            baseScale *= _enemyAttackAnimation.value;
          }
          
          // 计算补偿后的缩放值，让图标保持固定大小（不受地图缩放影响）
          final compensatedScale = baseScale / currentScale;
          
          return Transform.scale(
            scale: compensatedScale,
            child: Column(
              children: [
                // 血条
                Container(
                  width: bloodBarWidth,
                  height: 12, // 和玩家一样的血条高度
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: healthPercent,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // 敌人图片（带圆形边框）
                Container(
                  width: containerSize,
                  height: containerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.withOpacity(0.2), // 添加淡红色背景
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/enemies/敌人1.png',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                      errorBuilder: (context, error, stackTrace) {
                        // 如果图片加载失败，显示默认图标
                        return Icon(
                          Icons.pets,
                          color: Colors.white,
                          size: containerSize * 0.7,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }


  // 构建方向轮盘（拖拽摇杆）
  Widget _buildDirectionPad(MapService mapService, MapArea area) {
    return Positioned(
      left: 20,
      bottom: 100,  // 提高摇杆位置
      child: _JoystickWidget(
        onDirectionChanged: (dx, dy) => _movePlayerWithJoystick(mapService, area, dx, dy),
        onStop: () {
          mapService.stopAutoExplore();
          _startAutoResumeTimer(mapService);
        },
      ),
    );
  }

  // 启动自动恢复巡逻定时器
  void _startAutoResumeTimer(MapService mapService) {
    _autoResumeTimer?.cancel();
    _autoResumeTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && !mapService.isAutoExploring) {
        mapService.startAutoExplore();
        debugPrint('🤖 2秒后自动恢复巡逻');
      }
    });
  }

  // 摇杆控制玩家移动
  void _movePlayerWithJoystick(MapService mapService, MapArea area, double dx, double dy) {
    if (mapService.currentMapState == null) return;
    
    final currentPos = mapService.currentMapState!.playerPosition;
    final moveSpeed = 4.0; // 与自动巡逻速度一致
    
    final newPosition = MapPosition(
      x: (currentPos.x + dx * moveSpeed).clamp(0, area.width),
      y: (currentPos.y + dy * moveSpeed).clamp(0, area.height),
    );
    
    // 停止自动探索，手动控制
    mapService.stopAutoExplore();
    
    // 直接移动玩家（标记为手动控制）
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final playerLevel = gameProvider.player?.level ?? 1;
    mapService.movePlayer(newPosition, isManual: true, playerLevel: playerLevel);
    
    // 🆕 同步移动到其他玩家
    _syncPlayerPosition(newPosition);
    
    // 重新启动自动恢复定时器
    _startAutoResumeTimer(mapService);
  }
  
  /// 同步玩家位置到其他在线玩家
  void _syncPlayerPosition(MapPosition position) {
    // 检查 widget 是否已经被销毁
    if (!mounted) {
      return;
    }
    
    try {
      final socketService = Provider.of<SocketService>(context, listen: false);
      final mapService = Provider.of<MapService>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      
      // 只在失败时打印日志
      if (socketService.isConnected && mapService.currentMapId != null) {
        // 成功发送，不打印日志
        final playerId = gameProvider.player?.name ?? 'unknown';
        socketService.sendPlayerMove(
          mapService.currentMapId!,
          playerId,
          {'x': position.x, 'y': position.y},
        );
      } else {
        // 失败时才打印日志
        debugPrint('⚠️ 无法同步位置: Socket=${socketService.isConnected}, MapId=${mapService.currentMapId}');
      }
    } catch (e) {
      debugPrint('❌ 同步位置失败: $e');
    }
  }

  // 处理地图点击
  void _handleMapTap(TapDownDetails details, MapArea area, MapService mapService, double mapWidth, double mapHeight) {
    final tapX = details.localPosition.dx;
    final tapY = details.localPosition.dy;

    // 转换为地图坐标
    final mapX = (tapX / mapWidth) * area.width;
    final mapY = (tapY / mapHeight) * area.height;

    final newPosition = MapPosition(x: mapX, y: mapY);
    
    // 停止自动探索，手动控制
    mapService.stopAutoExplore();
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final playerLevel = gameProvider.player?.level ?? 1;
    mapService.movePlayer(newPosition, isManual: true, playerLevel: playerLevel);
    
    // 启动自动恢复定时器
    _startAutoResumeTimer(mapService);
  }

  // 辅助方法
  IconData _getAreaIcon(String areaId) {
    switch (areaId) {
      case 'newbie_forest':
        return Icons.forest;
      case 'dark_valley':
        return Icons.landscape;
      case 'ancient_ruins':
        return Icons.account_balance;
      default:
        return Icons.map;
    }
  }

  Color _getAreaColor(String areaId) {
    switch (areaId) {
      case 'newbie_forest':
        return Colors.green;
      case 'dark_valley':
        return Colors.purple;
      case 'ancient_ruins':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }


}

// 地图网格绘制器
class MapGridPainter extends CustomPainter {
  final MapArea area;

  MapGridPainter(this.area);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 0.5;

    final gridSize = 50.0;
    final horizontalLines = (size.height / gridSize).ceil();
    final verticalLines = (size.width / gridSize).ceil();

    // 绘制水平线
    for (int i = 0; i <= horizontalLines; i++) {
      final y = i * gridSize;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // 绘制垂直线
    for (int i = 0; i <= verticalLines; i++) {
      final x = i * gridSize;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 摇杆控制Widget
class _JoystickWidget extends StatefulWidget {
  final Function(double dx, double dy) onDirectionChanged;
  final VoidCallback onStop;

  const _JoystickWidget({
    required this.onDirectionChanged,
    required this.onStop,
  });

  @override
  State<_JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<_JoystickWidget> {
  Offset _knobPosition = Offset.zero;
  bool _isDragging = false;
  Timer? _moveTimer;
  
  static const double _joystickSize = 120.0;
  static const double _knobSize = 40.0;
  static const double _maxDistance = (_joystickSize - _knobSize) / 2;

  @override
  void dispose() {
    _moveTimer?.cancel();
    super.dispose();
  }

  void _startMoving() {
    _moveTimer?.cancel();
    _moveTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isDragging && _knobPosition != Offset.zero) {
        final distance = _knobPosition.distance;
        if (distance > 8) { // 增大死区，避免微小移动
          final normalizedX = _knobPosition.dx / _maxDistance;
          final normalizedY = _knobPosition.dy / _maxDistance;
          widget.onDirectionChanged(normalizedX, normalizedY);
        }
      }
    });
  }

  void _stopMoving() {
    _moveTimer?.cancel();
    widget.onStop();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        setState(() {
          _isDragging = true;
        });
        _startMoving();
      },
      onPanUpdate: (details) {
        if (_isDragging) {
          final center = Offset(_joystickSize / 2, _joystickSize / 2);
          final localPosition = details.localPosition - center;
          final distance = localPosition.distance;
          
          setState(() {
            if (distance <= _maxDistance) {
              _knobPosition = localPosition;
            } else {
              // 限制在最大距离内
              _knobPosition = localPosition * (_maxDistance / distance);
            }
          });
        }
      },
      onPanEnd: (details) {
        setState(() {
          _isDragging = false;
          _knobPosition = Offset.zero;
        });
        _stopMoving();
      },
      child: Container(
        width: _joystickSize,
        height: _joystickSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.3),
          border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
        ),
        child: Stack(
          children: [
            // 摇杆旋钮
            Positioned(
              left: _joystickSize / 2 - _knobSize / 2 + _knobPosition.dx,
              top: _joystickSize / 2 - _knobSize / 2 + _knobPosition.dy,
              child: Container(
                width: _knobSize,
                height: _knobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isDragging ? Colors.blue : Colors.blue.withOpacity(0.8),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.control_camera,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
