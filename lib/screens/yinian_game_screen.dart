import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../utils/image_assets.dart';
import '../screens/technique_screen.dart';
import '../screens/task_screen.dart';
import '../screens/achievement_screen.dart';
import 'shop_screen.dart';
import 'settings_screen.dart';
import 'character_info_screen.dart';
import 'map_screen.dart';
import '../services/audio_service.dart';

class YinianGameScreen extends StatefulWidget {
  const YinianGameScreen({super.key});

  @override
  State<YinianGameScreen> createState() => _YinianGameScreenState();
}

class _YinianGameScreenState extends State<YinianGameScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late AnimationController _expFloatController;
  late Animation<double> _floatingAnimation;
  late Animation<double> _expFloatAnimation;
  
  String _floatingExpText = '';
  bool _showFloatingExp = false;
  Timer? _expDisplayTimer;
  Timer? _expPercentageTimer;
  bool _showExpPercentage = false;
  bool _showBreakthroughDialog = false;
  double _breakthroughSecondsNeeded = 0;

  @override
  void initState() {
    super.initState();
    _floatingController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _expFloatController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _floatingAnimation = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );
    
    _expFloatAnimation = Tween<double>(begin: 0, end: -50).animate(
      CurvedAnimation(parent: _expFloatController, curve: Curves.easeOut),
    );
    
    // 启动自动显示经验值定时器
    _startExpDisplayTimer();
    
    // 启动经验百分比切换定时器
    _startExpPercentageTimer();
    
    // 不自动播放音乐，等待用户点击音乐按钮启动
  }
  
  void _startExpDisplayTimer() {
    _expDisplayTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _showAutoExpGain();
    });
  }
  
  void _startExpPercentageTimer() {
    _expPercentageTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          _showExpPercentage = !_showExpPercentage;
        });
      }
    });
  }
  
  void _showAutoExpGain() async {
    if (!mounted) return;
    
    // 获取当前玩家的经验值增长
    final gameProvider = context.read<GameProvider>();
    final player = gameProvider.player;
    if (player != null) {
      // 使用与trainOnce()相同的计算逻辑
      final baseExpGain = 10 + (player.level * 5);
      final actualExp = (baseExpGain * (1 + (player.spiritStones > 0 ? 0.1 : 0))).round();
      
      setState(() {
        _floatingExpText = '+$actualExp EXP';
        _showFloatingExp = true;
      });
      
      _expFloatController.reset();
      await _expFloatController.forward();
      
      if (mounted) {
        setState(() {
          _showFloatingExp = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _expFloatController.dispose();
    _expDisplayTimer?.cancel();
    _expPercentageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(ImageAssets.cultivationChamber),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部资源栏
              _buildTopBar(),
              
              // 主游戏区域
              Expanded(
                child: _buildMainGameArea(),
              ),
              
              // 底部属性面板已移除
              // _buildBottomAttributePanel(),
              
              // 底部导航栏
              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) return const SizedBox(height: 60);
        
        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // 左侧角色信息按钮
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CharacterInfoScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
                tooltip: '角色信息',
              ),
              
              const Spacer(),
              
              // 右侧功能按钮
              Row(
                children: [
                  Consumer<AudioService>(
                    builder: (context, audioService, child) {
                      return IconButton(
                        onPressed: () {
                          if (!audioService.hasUserInteracted) {
                            // 首次点击：启动音效系统并播放音乐
                            audioService.playGameplayMusic();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🎵 音效系统已启动'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
                            // 后续点击：切换音乐开关
                            if (audioService.isMusicEnabled) {
                              audioService.setMusicEnabled(false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🔇 音乐已关闭'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            } else {
                              audioService.setMusicEnabled(true);
                              audioService.playGameplayMusic();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🎵 音乐已开启'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          }
                        },
                        icon: Icon(
                          !audioService.hasUserInteracted 
                            ? Icons.volume_off
                            : audioService.isMusicEnabled 
                              ? Icons.volume_up 
                              : Icons.volume_mute,
                          color: !audioService.hasUserInteracted 
                            ? Colors.white
                            : audioService.isMusicEnabled 
                              ? Colors.green 
                              : Colors.red,
                        ),
                        tooltip: !audioService.hasUserInteracted 
                          ? '点击启动音乐'
                          : audioService.isMusicEnabled 
                            ? '点击关闭音乐' 
                            : '点击开启音乐',
                      );
                    },
                  ),
                  IconButton(
                    onPressed: () => _navigateToScreen(const SettingsScreen()),
                    icon: const Icon(Icons.settings, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildMainGameArea() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) return const Center(child: CircularProgressIndicator());
        
        return GestureDetector(
          onTap: () {
            // 点击其他地方时隐藏突破对话框
            if (_showBreakthroughDialog) {
              setState(() {
                _showBreakthroughDialog = false;
              });
            }
          },
          child: Stack(
            children: [
              // 中央战斗区域
              _buildCenterBattleArea(),
              
              // 浮动伤害数字
              _buildFloatingDamageNumbers(),
              
              // 境界信息面板
              _buildRealmInfoPanel(),
              
              // 悬浮的突破倒计时窗口
              if (_showBreakthroughDialog)
                _buildFloatingBreakthroughDialog(),
            ],
          ),
        );
      },
    );
  }


  Widget _buildCenterBattleArea() {
    return Center(
      child: Stack(
        children: [
          // 中央修仙角色 - 放置在石盘上
          Positioned(
            bottom: 230, // 调整垂直位置，让人物坐在背景中的石台上
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _floatingAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _floatingAnimation.value * 2), // 轻微浮动
                  child: _buildTransparentCharacter(),
                );
              },
            ),
          ),
          
          // 浮动经验值
          if (_showFloatingExp)
            Center(
              child: AnimatedBuilder(
                animation: _expFloatAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _expFloatAnimation.value),
                    child: Opacity(
                      opacity: 1 - _expFloatController.value,
                      child: Text(
                        _floatingExpText,
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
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
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // 构建完全透明的人物角色
  Widget _buildTransparentCharacter() {
    return SizedBox(
      width: 300, // 调整大小以适配石盘
      height: 300,
      child: Image.asset(
        ImageAssets.cultivator,
        width: 300,
        height: 300,
        fit: BoxFit.contain, // 保持比例，不裁剪
        errorBuilder: (context, error, stackTrace) {
          // 如果图片加载失败，显示一个透明的图标
          return Container(
            width: 300,
            height: 300,
            child: Icon(
              Icons.person,
              size: 150,
              color: Colors.blue.withOpacity(0.5),
            ),
          );
        },
      ),
    );
  }


  Widget _buildFloatingDamageNumbers() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return const SizedBox.shrink(); // 删除所有浮动伤害数字
      },
    );
  }

  Widget _buildRealmInfoPanel() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) return const SizedBox.shrink();
        
        return Positioned(
          bottom: 160, // 放置在人物下方，调高位置
          left: 20,
          right: 20,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 当前境界
                Stack(
                  children: [
                    // 白色描边
                    Text(
                      '${player.currentRealm.name}',
                      style: GoogleFonts.stick(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 4
                          ..color = Colors.white,
                      ),
                    ),
                    // 内部填充色
                    Text(
                      '${player.currentRealm.name}',
                      style: GoogleFonts.stick(
                        color: const Color.fromARGB(255, 7, 114, 255),
                        fontWeight: FontWeight.bold,
                        fontSize: 40,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // 经验进度
                Container(
                  width: 420,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color.fromARGB(255, 7, 114, 255).withOpacity(0.6), width: 3),
                  ),
                  child: Stack(
                    children: [
                      // 进度条
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: player.currentExp / player.currentRealm.maxExp,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color.fromARGB(255, 7, 114, 255),
                                  const Color.fromARGB(255, 100, 200, 255),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(255, 7, 114, 255).withOpacity(0.5),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 经验数值文字
                      Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 800),
                          child: Text(
                            _showExpPercentage 
                              ? '${((player.currentExp / player.currentRealm.maxExp) * 100).toStringAsFixed(1)}%'
                              : '${player.currentExp}/${player.currentRealm.maxExp}',
                            key: ValueKey(_showExpPercentage),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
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
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                // 突破倒计时
                Align(
                  alignment: Alignment.centerRight,
                  child: Consumer<GameProvider>(
                    builder: (context, gameProvider, child) {
                      final player = gameProvider.player;
                      if (player == null) return const SizedBox.shrink();
                      
                      // 计算还需要多少经验才能升级
                      final remainingExp = player.currentRealm.maxExp - player.currentExp;
                      
                      // 假设每2秒获得33经验（根据你的自动修炼设置）
                      final expPerSecond = 33.0 / 2.0; // 16.5经验/秒
                      
                      // 计算需要多少秒
                      final secondsNeeded = remainingExp / expPerSecond;
                      
                      // 转换为道年（1道年 = 15分钟 = 900秒）
                      final daoYears = (secondsNeeded / 900).ceil();
                      
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '下次突破：$daoYears道年',
                            style: GoogleFonts.stick(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              shadows: const [
                                Shadow(
                                  color: Colors.black,
                                  offset: Offset(1, 1),
                                  blurRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showBreakthroughDialog = !_showBreakthroughDialog;
                                _breakthroughSecondsNeeded = secondsNeeded;
                              });
                            },
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '?',
                                  style: GoogleFonts.stick(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingBreakthroughDialog() {
    return Positioned(
      bottom: 120, // 在问号上方
      right: 20,
      child: _BreakthroughTimeDialog(initialSecondsNeeded: _breakthroughSecondsNeeded),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.9),
        border: Border(
          top: BorderSide(color: Colors.grey.withOpacity(0.5)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(Icons.task_alt, '任务', () => _navigateToScreen(const TaskScreen())),
          _buildNavItem(Icons.book, '功法', () => _navigateToScreen(const TechniqueScreen())),
          _buildNavItem(Icons.sports_martial_arts, '战斗', () => _navigateToScreen(const MapScreen())),
          _buildNavItem(Icons.emoji_events, '成就', () => _navigateToScreen(const AchievementScreen())),
          _buildNavItem(Icons.store, '商店', () => _navigateToScreen(const ShopScreen())),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('导航按钮 $label 被点击了！');
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _navigateToScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => screen),
    );
  }

}

class _BreakthroughTimeDialog extends StatefulWidget {
  final double initialSecondsNeeded;
  
  const _BreakthroughTimeDialog({required this.initialSecondsNeeded});
  
  @override
  _BreakthroughTimeDialogState createState() => _BreakthroughTimeDialogState();
}

class _BreakthroughTimeDialogState extends State<_BreakthroughTimeDialog> {
  late double remainingSeconds;
  Timer? countdownTimer;
  
  @override
  void initState() {
    super.initState();
    remainingSeconds = widget.initialSecondsNeeded;
    
    // 启动每秒更新的定时器
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          remainingSeconds -= 1;
          if (remainingSeconds <= 0) {
            remainingSeconds = 0;
            timer.cancel();
          }
        });
      }
    });
  }
  
  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }
  
  String _formatTime(double seconds) {
    if (seconds <= 0) return '已完成突破！';
    
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final secs = (seconds % 60).floor();
    
    if (hours > 0) {
      return '${hours}小时${minutes}分钟${secs}秒';
    } else if (minutes > 0) {
      return '${minutes}分钟${secs}秒';
    } else {
      return '${secs}秒';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '真实突破时间',
            style: GoogleFonts.stick(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _formatTime(remainingSeconds),
            style: GoogleFonts.stick(
              color: remainingSeconds <= 0 ? Colors.green : Colors.amber,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
