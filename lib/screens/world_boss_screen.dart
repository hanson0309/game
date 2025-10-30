import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/world_boss.dart';
import '../providers/game_provider.dart';
import '../services/socket_service.dart';
import '../widgets/swipe_back_wrapper.dart';

class WorldBossScreen extends StatefulWidget {
  const WorldBossScreen({super.key});

  @override
  State<WorldBossScreen> createState() => _WorldBossScreenState();
}

class _WorldBossScreenState extends State<WorldBossScreen> with TickerProviderStateMixin {
  WorldBossBattle? _currentBattle;
  bool _isLoading = true;
  bool _isAttacking = false;
  Timer? _autoAttackTimer;
  
  // 动画控制器
  late AnimationController _bossShakeController;
  late AnimationController _damageFloatController;
  late Animation<double> _damageFloatAnimation;
  late Animation<double> _damageFadeAnimation;
  
  String _floatingDamageText = '';
  bool _showFloatingDamage = false;
  
  // 缓存服务引用
  SocketService? _cachedSocketService;

  @override
  void initState() {
    super.initState();
    
    // 初始化BOSS震动动画
    _bossShakeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // 初始化伤害漂浮动画
    _damageFloatController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _damageFloatAnimation = Tween<double>(begin: 0, end: -80).animate(
      CurvedAnimation(parent: _damageFloatController, curve: Curves.easeOut),
    );
    
    _damageFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _damageFloatController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );
    
    // 初始化世界BOSS
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWorldBoss();
    });
  }

  /// 初始化世界BOSS
  Future<void> _initializeWorldBoss() async {
    final socketService = Provider.of<SocketService>(context, listen: false);
    _cachedSocketService = socketService;
    
    if (!socketService.isConnected) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('未连接到服务器，请检查网络');
      return;
    }
    
    // 监听BOSS状态更新
    socketService.onBossStateUpdate = (data) {
      debugPrint('📥 收到BOSS状态更新: $data');
      _updateBossState(data);
    };
    
    // 监听玩家攻击
    socketService.onPlayerAttackBoss = (data) {
      debugPrint('⚔️ 玩家攻击BOSS: ${data['playerName']} 造成 ${data['damage']} 伤害');
      // 可以在这里添加其他玩家攻击的视觉效果
    };
    
    // 监听BOSS被击败
    socketService.onBossDefeated = (data) {
      debugPrint('🎉 BOSS被击败！');
      _showVictoryDialog(data);
    };
    
    // 请求加入世界BOSS战斗
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final playerId = gameProvider.player?.name ?? 'unknown';
    final playerName = gameProvider.player?.name ?? '未知玩家';
    final playerLevel = gameProvider.player?.level ?? 1;
    
    socketService.joinWorldBoss(playerId, playerName, playerLevel);
    
    setState(() {
      _isLoading = false;
    });
  }

  /// 更新BOSS状态
  void _updateBossState(Map<String, dynamic> data) {
    if (!mounted) return;
    
    setState(() {
      if (data['battle'] != null) {
        _currentBattle = WorldBossBattle.fromJson(data['battle']);
      }
    });
  }

  /// 攻击BOSS
  Future<void> _attackBoss() async {
    if (_isAttacking || _currentBattle == null || !_currentBattle!.boss.isAlive) {
      return;
    }
    
    setState(() {
      _isAttacking = true;
    });
    
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final socketService = Provider.of<SocketService>(context, listen: false);
    final player = gameProvider.player;
    
    if (player == null) return;
    
    // 计算伤害
    final baseDamage = player.actualAttack.toInt();
    final randomFactor = 0.8 + (DateTime.now().millisecond % 40) / 100; // 0.8-1.2倍随机
    final damage = (baseDamage * randomFactor).round();
    
    // 发送攻击请求
    socketService.attackWorldBoss(damage);
    
    // 触发动画
    _bossShakeController.forward().then((_) {
      _bossShakeController.reverse();
    });
    
    // 显示伤害数字
    _showDamageFloat(damage);
    
    // 攻击冷却
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (mounted) {
      setState(() {
        _isAttacking = false;
      });
    }
  }

  /// 显示伤害漂浮文字
  void _showDamageFloat(int damage) {
    setState(() {
      _floatingDamageText = '-$damage';
      _showFloatingDamage = true;
    });
    
    _damageFloatController.reset();
    _damageFloatController.forward();
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _showFloatingDamage = false;
        });
      }
    });
  }

  /// 切换自动攻击
  void _toggleAutoAttack() {
    if (_autoAttackTimer != null) {
      _autoAttackTimer?.cancel();
      _autoAttackTimer = null;
      setState(() {});
    } else {
      _autoAttackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _attackBoss();
      });
      setState(() {});
    }
  }

  /// 显示错误对话框
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('错误'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 返回上一页
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 显示胜利对话框
  void _showVictoryDialog(Map<String, dynamic> data) {
    final rewards = data['rewards'] as Map<String, dynamic>?;
    final topDamagers = data['topDamagers'] as List?;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            SizedBox(width: 8),
            Text('BOSS已被击败！'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rewards != null) ...[
                const Text('🎁 你的奖励:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('经验: +${rewards['exp'] ?? 0}'),
                Text('灵石: +${rewards['spiritStones'] ?? 0}'),
                if (rewards['items'] != null && (rewards['items'] as List).isNotEmpty)
                  Text('物品: ${(rewards['items'] as List).join(', ')}'),
                const SizedBox(height: 16),
              ],
              if (topDamagers != null && topDamagers.isNotEmpty) ...[
                const Text('🏆 伤害排行榜:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...topDamagers.take(5).map((record) {
                  final index = topDamagers.indexOf(record);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text('${index + 1}. ', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${record['playerName']} '),
                        Text('(Lv.${record['level']}) '),
                        const Spacer(),
                        Text('${record['totalDamage']}', style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 返回上一页
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _autoAttackTimer?.cancel();
    _bossShakeController.dispose();
    _damageFloatController.dispose();
    
    // 离开世界BOSS
    _cachedSocketService?.leaveWorldBoss();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SwipeBackScaffold(
      appBar: AppBar(
        title: const Text('世界BOSS'),
        backgroundColor: Colors.red.shade900,
        actions: [
          IconButton(
            icon: Icon(_autoAttackTimer != null ? Icons.pause : Icons.play_arrow),
            onPressed: _toggleAutoAttack,
            tooltip: _autoAttackTimer != null ? '停止自动攻击' : '开始自动攻击',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentBattle == null
              ? _buildNoBossView()
              : _buildBossView(),
    );
  }

  /// 构建无BOSS视图
  Widget _buildNoBossView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty, size: 80, color: Colors.grey.shade600),
          const SizedBox(height: 16),
          Text(
            '当前没有世界BOSS',
            style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            '世界BOSS将定期刷新',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  /// 构建BOSS视图
  Widget _buildBossView() {
    final battle = _currentBattle!;
    final boss = battle.boss;
    
    return Stack(
      children: [
        // 背景
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.red.shade900,
                Colors.black,
              ],
            ),
          ),
        ),
        
        // 主要内容
        SingleChildScrollView(
          child: Column(
            children: [
              // BOSS信息区域
              _buildBossInfo(boss),
              
              // 伤害排行榜
              _buildDamageRanking(battle),
              
              // 攻击按钮
              _buildAttackButton(),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
        
        // 伤害漂浮文字
        if (_showFloatingDamage)
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height * 0.3,
            child: AnimatedBuilder(
              animation: _damageFloatController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _damageFloatAnimation.value),
                  child: Opacity(
                    opacity: _damageFadeAnimation.value,
                    child: Center(
                      child: Text(
                        _floatingDamageText,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              offset: Offset(2, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// 构建BOSS信息
  Widget _buildBossInfo(WorldBoss boss) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // BOSS名称和等级
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                boss.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.red,
                      offset: Offset(0, 0),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Lv.${boss.level}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // BOSS描述
          Text(
            boss.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade300,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          
          // BOSS图像（震动动画）
          AnimatedBuilder(
            animation: _bossShakeController,
            builder: (context, child) {
              final shake = _bossShakeController.value * 10;
              return Transform.translate(
                offset: Offset(shake - 5, 0),
                child: child,
              );
            },
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.red.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.pets,
                  size: 150,
                  color: Colors.red.shade300,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // 血量条
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '生命值',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    '${boss.currentHealth} / ${boss.maxHealth}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: boss.healthPercentage,
                  minHeight: 20,
                  backgroundColor: Colors.grey.shade800,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    boss.healthPercentage > 0.5
                        ? Colors.green
                        : boss.healthPercentage > 0.2
                            ? Colors.orange
                            : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(boss.healthPercentage * 100).toStringAsFixed(1)}%',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建伤害排行榜
  Widget _buildDamageRanking(WorldBossBattle battle) {
    final topDamagers = battle.topDamagers;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade900, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.leaderboard, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              const Text(
                '伤害排行榜',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                '参与人数: ${battle.participantCount}',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (topDamagers.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  '暂无数据',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            )
          else
            ...topDamagers.asMap().entries.map((entry) {
              final index = entry.key;
              final record = entry.value;
              return _buildRankingItem(index + 1, record);
            }).toList(),
        ],
      ),
    );
  }

  /// 构建排行榜项
  Widget _buildRankingItem(int rank, PlayerDamageRecord record) {
    Color rankColor;
    IconData rankIcon;
    
    if (rank == 1) {
      rankColor = Colors.amber;
      rankIcon = Icons.emoji_events;
    } else if (rank == 2) {
      rankColor = Colors.grey.shade400;
      rankIcon = Icons.emoji_events;
    } else if (rank == 3) {
      rankColor = Colors.brown.shade400;
      rankIcon = Icons.emoji_events;
    } else {
      rankColor = Colors.white70;
      rankIcon = Icons.person;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: rank <= 3 ? rankColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rank <= 3 ? rankColor.withOpacity(0.3) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(rankIcon, color: rankColor, size: 24),
          const SizedBox(width: 8),
          Text(
            '$rank',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: rankColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.playerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Lv.${record.level} • ${record.hitCount}次攻击',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${record.totalDamage}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              Text(
                '平均: ${record.averageDamage.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建攻击按钮
  Widget _buildAttackButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: _isAttacking ? null : _attackBoss,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flash_on, size: 28),
            const SizedBox(width: 8),
            Text(
              _isAttacking ? '攻击中...' : '攻击',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
