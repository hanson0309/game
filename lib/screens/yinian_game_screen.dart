import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_localizations.dart';
import '../providers/game_provider.dart';
import '../utils/image_assets.dart';
import '../utils/game_icons.dart';
import '../utils/model_localizations.dart';
import '../utils/item_localizer.dart';
import '../screens/technique_screen.dart';
import '../screens/task_screen.dart';
import '../screens/achievement_screen.dart';
import 'shop_screen.dart';
import 'settings_screen.dart';
import 'character_info_screen.dart';
import '../screens/guild_screen.dart';
import 'boss_room_screen.dart';
import 'map_screen.dart';
import '../services/audio_service.dart';
import '../services/task_service.dart';
import '../services/achievement_service.dart';
import '../models/equipment_item.dart';
import '../test_cloud_sync.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';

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

  // 页面导航相关
  int _currentPageIndex = 0;
  bool _isMoreMenuExpanded = false; // 更多菜单是否展开
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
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

    // 尝试自动启动音乐，如果失败则显示提示
    _tryAutoStartMusic();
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

  // 尝试自动启动音乐，失败时显示提示
  void _tryAutoStartMusic() async {
    try {
      final audioService = context.read<AudioService>();
      // 延迟500ms确保界面加载完成
      await Future.delayed(const Duration(milliseconds: 500));

      // 尝试自动播放音乐
      await audioService.playGameplayMusic();
      debugPrint('🎵 背景音乐自动启动成功');
    } catch (e) {
      debugPrint('⚠️ 自动启动音乐失败: $e');

      // 如果自动启动失败（通常是Web浏览器限制），显示用户提示
      if (mounted) {
        Timer(const Duration(seconds: 2), () {
          if (mounted) {
            final audioService = context.read<AudioService>();
            if (!audioService.hasUserInteracted) {
              final l10n = AppLocalizations.of(context)!;
              FloatingNotification.showInfo(
                context,
                l10n.main_notif_music_hint,
              );
            }
          }
        });
      }
    }
  }

  void _showAutoExpGain() async {
    if (!mounted) return;

    // 获取当前玩家的经验值增长
    final gameProvider = context.read<GameProvider>();
    final player = gameProvider.player;
    if (player != null) {
      // 使用与trainOnce()相同的计算逻辑
      final baseExpGain = 10 + (player.level * 5);
      final actualExp =
          (baseExpGain * (1 + (player.spiritStones > 0 ? 0.1 : 0))).round();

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
    _pageController.dispose();
    _floatingController.dispose();
    _expFloatController.dispose();
    _expDisplayTimer?.cancel();
    _expPercentageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Stack(
        children: [
          // 全屏背景图（不受SafeArea限制）
          if (_currentPageIndex == 0)
            Positioned.fill(
              child: Image.asset(
                ImageAssets.cultivationChamber,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),

          // UI内容（受SafeArea保护）
          SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    // 顶部资源栏 - 只在修炼页面显示
                    if (_currentPageIndex == 0) _buildTopBar(),

                    // 主游戏区域 - 使用 PageView 实现平滑切换
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        onPageChanged: (index) {
                          setState(() {
                            _currentPageIndex = index;
                          });
                        },
                        children: [
                          _buildMainGameArea(), // 0 - 修炼（主页）
                          const CharacterInfoScreen(), // 1 - 人物
                          const TechniqueScreen(), // 2 - 功法
                          const GuildScreen(), // 3 - 工会
                          const ShopScreen(), // 4 - 商店
                          const MapScreen(), // 5 - 战斗
                        ],
                      ),
                    ),

                    // 底部导航栏
                    _buildBottomNavigation(),
                  ],
                ),

                // 展开的更多菜单（任务和成就）
                if (_isMoreMenuExpanded) _buildExpandedMoreMenu(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) return const SizedBox(height: 60);

        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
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
                            FloatingNotification.showSuccess(
                              context,
                              l10n.main_notif_music_started,
                            );
                          } else {
                            // 后续点击：切换音乐开关
                            if (audioService.isMusicEnabled) {
                              audioService.setMusicEnabled(false);
                              FloatingNotification.showInfo(
                                context,
                                l10n.main_notif_music_off,
                              );
                            } else {
                              audioService.setMusicEnabled(true);
                              audioService.playGameplayMusic();
                              FloatingNotification.showSuccess(
                                context,
                                l10n.main_notif_music_on,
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
                            ? l10n.main_tooltip_music_start
                            : audioService.isMusicEnabled
                            ? l10n.main_tooltip_music_off
                            : l10n.main_tooltip_music_on,
                      );
                    },
                  ),
                  // 更多按钮（展开任务和成就）
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isMoreMenuExpanded = !_isMoreMenuExpanded;
                          });
                        },
                        icon: Icon(
                          _isMoreMenuExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: Colors.white,
                        ),
                        tooltip: l10n.main_tooltip_more,
                      ),
                      // 红点提示（当有可领取的任务或成就时显示）
                      Consumer<GameProvider>(
                        builder: (context, gameProvider, child) {
                          final hasClaimable = _hasClaimableTasksOrAchievements(
                            gameProvider,
                          );
                          if (!hasClaimable) return const SizedBox.shrink();

                          return Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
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
        if (player == null)
          return const Center(child: CircularProgressIndicator());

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

              // 浮动的突破倒计时窗口
              if (_showBreakthroughDialog) _buildFloatingBreakthroughDialog(),

              // 左下角丹药按钮
              _buildPillButton(),

              // 临时测试按钮（右下角）
              _buildTestButton(),

              // 药堂按钮（人物左上角）
              _buildPharmacyButton(),

              // 铁匠铺按钮（人物右上角）
              _buildBlacksmithButton(),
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

        final l10n = AppLocalizations.of(context)!;
        final realmIconPath = GameIcons.getRealmIcon(player.currentRealm.name);

        return Positioned(
          bottom: 160,
          left: 20,
          right: 20,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 境界图标和名称
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (realmIconPath != null)
                      Image.asset(
                        realmIconPath,
                        width: 48,
                        height: 48,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    if (realmIconPath != null) const SizedBox(width: 12),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Stack(
                          children: [
                            Text(
                              player.getLocalizedFullRealmName(l10n),
                              maxLines: 1,
                              style: GoogleFonts.stick(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                foreground: Paint()
                                  ..style = PaintingStyle.stroke
                                  ..strokeWidth = 4
                                  ..color = Colors.white,
                              ),
                            ),
                            Text(
                              player.getLocalizedFullRealmName(l10n),
                              maxLines: 1,
                              style: GoogleFonts.stick(
                                color: const Color.fromARGB(255, 7, 114, 255),
                                fontWeight: FontWeight.bold,
                                fontSize: 40,
                              ),
                            ),
                          ],
                        ),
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
                    border: Border.all(
                      color: const Color.fromARGB(
                        255,
                        7,
                        114,
                        255,
                      ).withOpacity(0.6),
                      width: 3,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // 进度条
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: player.levelProgress,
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
                                  color: const Color.fromARGB(
                                    255,
                                    7,
                                    114,
                                    255,
                                  ).withOpacity(0.5),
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
                                ? '${(player.levelProgress * 100).toStringAsFixed(1)}%'
                                : '${player.currentExp}/${player.expForCurrentLayer}',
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
                      final l10n = AppLocalizations.of(context)!;

                      // 计算还需要多少经验才能升级
                      final remainingExp =
                          player.currentRealm.maxExp - player.currentExp;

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
                            l10n.main_breakthrough_next(daoYears),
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
                                _showBreakthroughDialog =
                                    !_showBreakthroughDialog;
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
      child: _BreakthroughTimeDialog(
        initialSecondsNeeded: _breakthroughSecondsNeeded,
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 65 + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.inkMid.withValues(alpha: 0.95),
            AppColors.inkDark.withValues(alpha: 0.95),
          ],
        ),
        border: Border(
          top: BorderSide(
            color: AppColors.goldPrimary.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            'assets/navigation/cultivation.png',
            l10n.main_nav_cultivation,
            0,
          ),
          _buildNavItem(
            'assets/navigation/character.png',
            l10n.main_nav_character,
            1,
          ),
          _buildNavItem(
            'assets/navigation/technique.png',
            l10n.main_nav_technique,
            2,
          ),
          _buildNavItem('assets/navigation/guild.png', l10n.main_nav_guild, 3),
          _buildNavItem('assets/navigation/shop.png', l10n.main_nav_shop, 4),
          _buildNavItem(
            'assets/navigation/cultivator.png',
            l10n.main_nav_battle,
            5,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String iconPath, String label, int pageIndex) {
    final isSelected = _currentPageIndex == pageIndex;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('导航按钮 $label 被点击了！');
          _pageController.animateToPage(
            pageIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          setState(() {
            _isMoreMenuExpanded = false;
          });
        },
        borderRadius: AppRadius.button,
        child: Container(
          padding: AppSpacing.paddingSm,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconPath,
                width: 24,
                height: 24,
                color: isSelected
                    ? AppColors.goldPrimary
                    : AppColors.textPrimary,
              ),
              AppSpacing.gapXs,
              Text(
                label,
                style: AppTextStyles.small.copyWith(
                  color: isSelected
                      ? AppColors.goldPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 20,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientGoldCyan,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen));
  }

  // 检查是否有可领取的任务或成就
  bool _hasClaimableTasksOrAchievements(GameProvider gameProvider) {
    // 检查任务服务
    final taskService = Provider.of<TaskService>(context, listen: false);
    final hasClaimableTasks = taskService.claimableTasks.isNotEmpty;

    // 检查成就服务
    final achievementService = Provider.of<AchievementService>(
      context,
      listen: false,
    );
    final hasClaimableAchievements =
        achievementService.claimableAchievements.isNotEmpty;

    return hasClaimableTasks || hasClaimableAchievements;
  }

  // 构建展开的更多菜单
  Widget _buildExpandedMoreMenu() {
    final l10n = AppLocalizations.of(context)!;
    return Positioned(
      top: 60, // 在顶部栏下方
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 任务按钮
              InkWell(
                onTap: () {
                  setState(() {
                    _isMoreMenuExpanded = false;
                  });
                  _navigateToScreen(const TaskScreen());
                },
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Image.asset(
                          'assets/menu/task.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.main_menu_task,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      // 红点提示
                      Consumer<TaskService>(
                        builder: (context, taskService, child) {
                          final hasClaimable =
                              taskService.claimableTasks.isNotEmpty;
                          if (!hasClaimable) return const SizedBox(width: 8);

                          return Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.grey.withOpacity(0.3), height: 1),
              // 成就按钮
              InkWell(
                onTap: () {
                  setState(() {
                    _isMoreMenuExpanded = false;
                  });
                  _navigateToScreen(const AchievementScreen());
                },
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Image.asset(
                          'assets/menu/achievement.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.main_menu_achievement,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      // 红点提示
                      Consumer<AchievementService>(
                        builder: (context, achievementService, child) {
                          final hasClaimable = achievementService
                              .claimableAchievements
                              .isNotEmpty;
                          if (!hasClaimable) return const SizedBox(width: 8);

                          return Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.grey.withOpacity(0.3), height: 1),
              // 世界Boss按钮
              InkWell(
                onTap: () {
                  setState(() {
                    _isMoreMenuExpanded = false;
                  });
                  _navigateToScreen(const BossRoomScreen());
                },
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Image.asset(
                          'assets/menu/world_boss.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.main_menu_world_boss,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.grey.withOpacity(0.3), height: 1),
              // 设置按钮
              InkWell(
                onTap: () {
                  setState(() {
                    _isMoreMenuExpanded = false;
                  });
                  _navigateToScreen(const SettingsScreen());
                },
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Image.asset(
                          'assets/menu/settings.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.main_menu_settings,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.grey.withOpacity(0.3), height: 1),
              // 云端测试按钮
              InkWell(
                onTap: () {
                  setState(() {
                    _isMoreMenuExpanded = false;
                  });
                  _navigateToScreen(const CloudSyncTestPage());
                },
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        child: Icon(
                          Icons.cloud_sync,
                          color: Colors.blue,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.main_menu_cloud_test,
                          style: TextStyle(color: Colors.blue, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 获取本地化的材料名称
  String _getLocalizedMaterialName(String materialId) {
    final l10n = AppLocalizations.of(context)!;
    switch (materialId) {
      case '灵石':
        return l10n.character_resources_spirit_stones;
      case '灵草':
        return l10n.forge_material_spirit_herbs;
      case '血莲':
        return 'Blood Lotus';
      case '蓝晶':
        return 'Aquamarine';
      case '铁矿':
        return l10n.forge_material_iron_ore;
      case '钢材':
        return l10n.forge_material_steel;
      case '魔晶':
        return l10n.forge_material_magic_crystal;
      default:
        return materialId;
    }
  }

  // 构建左下角丹药按钮
  Widget _buildPillButton() {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final expPillCount = gameProvider.getItemCount('经验丹');

        return Positioned(
          bottom: 80,
          left: 20,
          child: GestureDetector(
            onTap: () => _showExpPillDialog(gameProvider, expPillCount),
            child: Stack(
              children: [
                Image.asset(
                  'assets/items/consumables/advanced_potion.png',
                  width: 70,
                  height: 70,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.amber.withOpacity(0.8),
                            Colors.orange.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(35),
                      ),
                      child: Icon(
                        Icons.medication,
                        color: Colors.white,
                        size: 32,
                      ),
                    );
                  },
                ),
                if (expPillCount > 0)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        '$expPillCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 显示经验丹使用对话框
  void _showExpPillDialog(GameProvider gameProvider, int expPillCount) {
    final l10n = AppLocalizations.of(context)!;
    if (expPillCount <= 0) {
      FloatingNotification.showWarning(context, l10n.main_pill_no_pills);
      return;
    }

    int selectedCount = 1;
    final maxCount = expPillCount > 10 ? 10 : expPillCount;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.9),
                      Colors.grey[900]!.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.amber.withOpacity(0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 标题
                    Row(
                      children: [
                        Icon(Icons.medication, color: Colors.amber, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          l10n.main_pill_dialog_title,
                          style: GoogleFonts.stick(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 当前拥有数量
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.amber.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.main_pill_current_count,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            l10n.main_pill_count_value(expPillCount),
                            style: TextStyle(
                              color: Colors.amber,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 使用数量选择
                    Text(
                      l10n.main_pill_use_count(selectedCount),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 滑条
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.amber,
                        inactiveTrackColor: Colors.amber.withOpacity(0.3),
                        thumbColor: Colors.amber,
                        overlayColor: Colors.amber.withOpacity(0.2),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 12,
                        ),
                        trackHeight: 6,
                      ),
                      child: Slider(
                        value: selectedCount.toDouble(),
                        min: 1,
                        max: maxCount.toDouble(),
                        divisions: maxCount > 1 ? maxCount - 1 : null,
                        onChanged: (value) {
                          setState(() {
                            selectedCount = value.round();
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 效果预览
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.amber.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.main_pill_effect_preview(50 * selectedCount),
                            style: TextStyle(
                              color: Colors.amber,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 按钮
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: Colors.grey.withOpacity(0.5),
                                ),
                              ),
                            ),
                            child: Text(
                              l10n.common_cancel,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.amber, Colors.orange],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                _useExpPills(gameProvider, selectedCount);
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                l10n.main_pill_use_confirm,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 使用经验丹
  void _useExpPills(GameProvider gameProvider, int count) {
    final l10n = AppLocalizations.of(context)!;
    int successCount = 0;

    for (int i = 0; i < count; i++) {
      final success = gameProvider.useItem('经验丹');
      if (success) {
        successCount++;
      } else {
        break; // 如果使用失败（数量不足），停止使用
      }
    }

    if (successCount > 0) {
      FloatingNotification.showSuccess(
        context,
        l10n.main_pill_use_success(successCount, 50 * successCount),
      );
    } else {
      FloatingNotification.showError(context, l10n.main_pill_use_failed);
    }
  }

  // 临时测试按钮
  Widget _buildTestButton() {
    final l10n = AppLocalizations.of(context)!;
    return Positioned(
      bottom: 80,
      right: 20,
      child: FloatingActionButton(
        heroTag: 'test_materials_button',
        onPressed: () {
          final gameProvider = context.read<GameProvider>();
          gameProvider.addTestMaterials();
          FloatingNotification.showReward(
            context,
            l10n.main_notif_test_materials,
          );
        },
        backgroundColor: Colors.orange,
        child: const Icon(Icons.build, color: Colors.white),
        tooltip: l10n.main_tooltip_test_materials,
      ),
    );
  }

  // 药堂按钮（人物左上角）
  Widget _buildPharmacyButton() {
    return Positioned(
      top: 180,
      left: 80,
      child: GestureDetector(
        onTap: () => _showPharmacyDialog(),
        child: Image.asset(
          'assets/shop/pill_pharmacy.png',
          width: 100,
          height: 100,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.withOpacity(0.8),
                    Colors.teal.withOpacity(0.6),
                  ],
                ),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(Icons.local_pharmacy, color: Colors.white, size: 28),
            );
          },
        ),
      ),
    );
  }

  // 铁匠铺按钮（人物右上角）
  Widget _buildBlacksmithButton() {
    return Positioned(
      top: 180,
      right: 80,
      child: GestureDetector(
        onTap: () => _showBlacksmithDialog(),
        child: Image.asset(
          'assets/shop/weapons_workshop.png',
          width: 100,
          height: 100,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.withOpacity(0.8),
                    Colors.red.withOpacity(0.6),
                  ],
                ),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(Icons.build, color: Colors.white, size: 28),
            );
          },
        ),
      ),
    );
  }

  // 显示药堂对话框
  void _showPharmacyDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 450,
            height: 600,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.9),
                  Colors.green[900]!.withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.green.withOpacity(0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // 标题
                Row(
                  children: [
                    Icon(Icons.local_pharmacy, color: Colors.green, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      l10n.main_pharmacy_title,
                      style: GoogleFonts.stick(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 丹药制作列表
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildPillCraftItem(
                          l10n.main_pharmacy_exp_pill,
                          'Experience Pill',
                          Icons.trending_up,
                          Colors.amber,
                          l10n.main_pharmacy_exp_pill_desc,
                          {'灵草': 2, '灵石': 10},
                          () => _craftPill('经验丹', l10n.main_pharmacy_exp_pill, {
                            '灵草': 2,
                            '灵石': 10,
                          }),
                        ),
                        const SizedBox(height: 12),
                        _buildPillCraftItem(
                          l10n.main_pharmacy_healing_pill,
                          'Healing Pill',
                          Icons.favorite,
                          Colors.red,
                          l10n.main_pharmacy_healing_pill_desc,
                          {'血莲': 1, '灵石': 15},
                          () => _craftPill(
                            '疗伤丹',
                            l10n.main_pharmacy_healing_pill,
                            {'血莲': 1, '灵石': 15},
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildPillCraftItem(
                          l10n.main_pharmacy_mana_pill,
                          'Mana Pill',
                          Icons.auto_awesome,
                          Colors.blue,
                          l10n.main_pharmacy_mana_pill_desc,
                          {'蓝晶': 1, '灵石': 12},
                          () => _craftPill(
                            '回灵丹',
                            l10n.main_pharmacy_mana_pill,
                            {'蓝晶': 1, '灵石': 12},
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 关闭按钮
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green, Colors.teal],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      l10n.common_close,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 构建丹药制作项目
  Widget _buildPillCraftItem(
    String pillName,
    String pillId,
    IconData icon,
    Color color,
    String description,
    Map<String, int> materials,
    VoidCallback onCraft,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final iconPath = GameIcons.getIconPath(pillId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 丹药信息
          Row(
            children: [
              // 使用图片替代圆形图标
              if (iconPath != null)
                Image.asset(
                  iconPath,
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withOpacity(0.8),
                            color.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Icon(icon, color: Colors.white, size: 24),
                    );
                  },
                )
              else
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.8), color.withOpacity(0.6)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pillName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 材料需求
          Text(
            l10n.main_pharmacy_materials_needed,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: materials.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.4), width: 1),
                ),
                child: Text(
                  '${_getLocalizedMaterialName(entry.key)} x${entry.value}',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 制作按钮
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextButton(
                onPressed: onCraft,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.main_pharmacy_craft_button,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 制作丹药
  void _craftPill(
    String pillName,
    String displayName,
    Map<String, int> materials,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = context.read<GameProvider>();

    // 检查所有材料是否足够
    for (final entry in materials.entries) {
      final materialName = entry.key;
      final neededAmount = entry.value;

      if (materialName == '灵石') {
        // 检查灵石
        if (gameProvider.player!.spiritStones < neededAmount) {
          FloatingNotification.showError(
            context,
            l10n.main_craft_insufficient_stones(neededAmount),
          );
          return;
        }
      } else {
        // 检查制作材料
        final currentAmount = gameProvider.getItemCount(materialName);
        if (currentAmount < neededAmount) {
          FloatingNotification.showError(
            context,
            l10n.main_craft_insufficient_material(
              _getLocalizedMaterialName(materialName),
              neededAmount,
              currentAmount,
            ),
          );
          return;
        }
      }
    }

    // 消耗所有材料
    for (final entry in materials.entries) {
      final materialName = entry.key;
      final neededAmount = entry.value;

      if (materialName == '灵石') {
        // 扣除灵石
        gameProvider.player!.spiritStones -= neededAmount;
      } else {
        // 扣除制作材料
        for (int i = 0; i < neededAmount; i++) {
          gameProvider.useItem(materialName);
        }
      }
    }

    // 添加制作的丹药
    gameProvider.addItemToInventory(pillName, 1);

    // 显示成功消息
    FloatingNotification.showSuccess(
      context,
      l10n.main_craft_success(displayName),
    );

    // 关闭对话框
    Navigator.of(context).pop();
  }

  // 显示铁匠铺对话框
  void _showBlacksmithDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 450,
            height: 600,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.9),
                  Colors.orange[900]!.withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.orange.withOpacity(0.6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  // 标题
                  Row(
                    children: [
                      Icon(Icons.build, color: Colors.orange, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        l10n.main_blacksmith_title,
                        style: GoogleFonts.stick(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 标签栏
                  TabBar(
                    indicatorColor: Colors.orange,
                    labelColor: Colors.orange,
                    unselectedLabelColor: Colors.white60,
                    tabs: [
                      Tab(text: l10n.main_blacksmith_tab_craft),
                      Tab(text: l10n.main_blacksmith_tab_enhance),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 标签内容
                  Expanded(
                    child: TabBarView(
                      children: [_buildCraftingTab(), _buildEnhancementTab()],
                    ),
                  ),

                  // 关闭按钮
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange, Colors.red],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        l10n.common_close,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 打造标签页
  Widget _buildCraftingTab() {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildWeaponCraftItem(
            l10n.main_blacksmith_iron_sword,
            'Iron Sword',
            Icons.flash_on,
            Colors.grey,
            l10n.main_blacksmith_iron_sword_desc,
            {'铁矿': 3, '灵石': 20},
            () => _craftWeapon('铁剑', l10n.main_blacksmith_iron_sword, {
              '铁矿': 3,
              '灵石': 20,
            }),
          ),
          const SizedBox(height: 12),
          _buildWeaponCraftItem(
            l10n.main_blacksmith_steel_blade,
            'Steel Blade',
            Icons.sports_martial_arts,
            Colors.blueGrey,
            l10n.main_blacksmith_steel_blade_desc,
            {'钢材': 2, '灵石': 35},
            () => _craftWeapon('钢刀', l10n.main_blacksmith_steel_blade, {
              '钢材': 2,
              '灵石': 35,
            }),
          ),
          const SizedBox(height: 12),
          _buildWeaponCraftItem(
            l10n.main_blacksmith_magic_staff,
            'Magic Staff',
            Icons.auto_awesome,
            Colors.purple,
            l10n.main_blacksmith_magic_staff_desc,
            {'魔晶': 1, '灵石': 40},
            () => _craftWeapon('法杖', l10n.main_blacksmith_magic_staff, {
              '魔晶': 1,
              '灵石': 40,
            }),
          ),
        ],
      ),
    );
  }

  // 强化标签页
  Widget _buildEnhancementTab() {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        if (gameProvider.globalInventory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 80,
                  color: Colors.white30,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.main_enhance_empty_title,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.main_enhance_empty_subtitle,
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
          );
        }

        // 按名称分组装备
        final Map<String, List<EquipmentItem>> groupedEquipment = {};
        for (final equipment in gameProvider.globalInventory) {
          groupedEquipment.putIfAbsent(equipment.name, () => []).add(equipment);
        }

        return Column(
          children: [
            // 顶部提示区域
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.withOpacity(0.2),
                    Colors.red.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.main_enhance_select_title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          l10n.main_enhance_requirements,
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 装备网格
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.75,
                ),
                itemCount: groupedEquipment.length,
                itemBuilder: (context, index) {
                  final entry = groupedEquipment.entries.elementAt(index);
                  final equipment = entry.value.first;
                  final count = entry.value.length;
                  final canUpgrade = count >= 3;

                  return _buildEquipmentCard(
                    equipment,
                    count,
                    canUpgrade,
                    gameProvider,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // 装备卡片
  Widget _buildEquipmentCard(
    EquipmentItem equipment,
    int count,
    bool canUpgrade,
    GameProvider gameProvider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final iconPath = GameIcons.getIconPath(equipment.name);

    return GestureDetector(
      onTap: canUpgrade
          ? () => _showUpgradeConfirmDialog(equipment, gameProvider)
          : null,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: canUpgrade
                ? [Colors.orange.withOpacity(0.3), Colors.red.withOpacity(0.2)]
                : [
                    Colors.black.withOpacity(0.5),
                    Colors.black.withOpacity(0.3),
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: canUpgrade ? Colors.orange : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: canUpgrade
              ? [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // 主要内容
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 装备图标（无边框）
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: iconPath != null
                        ? Image.asset(
                            iconPath,
                            width: 60,
                            height: 60,
                            fit: BoxFit.contain,
                          )
                        : Icon(
                            Icons.shield,
                            color: equipment.qualityColor,
                            size: 60,
                          ),
                  ),
                  const SizedBox(height: 8),

                  // 装备名称
                  Text(
                    equipment.name,
                    style: TextStyle(
                      color: equipment.qualityColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // 装备属性
                  Text(
                    equipment.description,
                    style: TextStyle(color: Colors.white70, fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // 数量标签（右上角）
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: canUpgrade ? Colors.orange : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  'x$count',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // 可合成标签（底部）
            if (canUpgrade)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange, Colors.deepOrange],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    l10n.main_enhance_can_synthesize,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 显示合成确认对话框
  void _showUpgradeConfirmDialog(
    EquipmentItem equipment,
    GameProvider gameProvider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final upgradeCost = 100;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          title: Text(
            l10n.main_enhance_dialog_title,
            style: TextStyle(color: Colors.orange),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.main_enhance_dialog_confirm,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.main_enhance_dialog_input(equipment.displayName),
                style: TextStyle(color: equipment.qualityColor, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Icon(Icons.arrow_downward, color: Colors.orange, size: 32),
              const SizedBox(height: 8),
              Text(
                l10n.main_enhance_dialog_output(equipment.name),
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.main_enhance_dialog_cost(upgradeCost),
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                l10n.main_enhance_dialog_bonus,
                style: TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.common_cancel,
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _upgradeEquipment(equipment, upgradeCost, gameProvider);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: Text(l10n.main_enhance_dialog_synthesize),
            ),
          ],
        );
      },
    );
  }

  // 合成装备（3个合1个，属性提升）
  void _upgradeEquipment(
    EquipmentItem equipment,
    int cost,
    GameProvider gameProvider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (gameProvider.player!.spiritStones < cost) {
      FloatingNotification.showWarning(
        context,
        l10n.main_enhance_insufficient_stones,
      );
      return;
    }

    // 找到3个相同装备
    final sameEquipment = gameProvider.globalInventory
        .where((e) => e.name == equipment.name)
        .take(3)
        .toList();

    if (sameEquipment.length < 3) {
      FloatingNotification.showWarning(
        context,
        l10n.main_enhance_insufficient_equipment,
      );
      return;
    }

    // 扣除灵石
    gameProvider.player!.spiritStones -= cost;

    // 移除3个装备
    for (final eq in sameEquipment) {
      gameProvider.globalInventory.remove(eq);
    }

    // 创建新装备（属性提升30%）
    final newEquipment = EquipmentItem(
      equipment.name,
      equipment.description,
      equipment.icon,
      equipment.color,
      equipment.id,
      iconPath: equipment.iconPath,
      attackBonus: equipment.attackBonus * 1.3,
      defenseBonus: equipment.defenseBonus * 1.3,
      healthBonus: equipment.healthBonus * 1.3,
      manaBonus: equipment.manaBonus * 1.3,
    );

    // 添加新装备
    gameProvider.globalInventory.add(newEquipment);
    gameProvider.notifyListeners();

    FloatingNotification.showSuccess(
      context,
      l10n.main_enhance_success(newEquipment.displayName),
    );
  }

  // 构建武器制作项目
  Widget _buildWeaponCraftItem(
    String weaponName,
    String weaponId,
    IconData icon,
    Color color,
    String description,
    Map<String, int> materials,
    VoidCallback onCraft,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final iconPath = GameIcons.getIconPath(weaponId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 武器信息
          Row(
            children: [
              // 使用图片替代圆形图标
              if (iconPath != null)
                Image.asset(
                  iconPath,
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withOpacity(0.8),
                            color.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Icon(icon, color: Colors.white, size: 24),
                    );
                  },
                )
              else
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.8), color.withOpacity(0.6)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weaponName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 材料需求
          Text(
            l10n.main_pharmacy_materials_needed,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: materials.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.4), width: 1),
                ),
                child: Text(
                  '${_getLocalizedMaterialName(entry.key)} x${entry.value}',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 制作按钮
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextButton(
                onPressed: onCraft,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.main_blacksmith_forge_button,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 制作武器
  void _craftWeapon(
    String weaponName,
    String displayName,
    Map<String, int> materials,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = context.read<GameProvider>();

    // 检查所有材料是否足够
    for (final entry in materials.entries) {
      final materialName = entry.key;
      final neededAmount = entry.value;

      if (materialName == '灵石') {
        // 检查灵石
        if (gameProvider.player!.spiritStones < neededAmount) {
          FloatingNotification.showError(
            context,
            l10n.main_craft_insufficient_stones(neededAmount),
          );
          return;
        }
      } else {
        // 检查制作材料
        final currentAmount = gameProvider.getItemCount(materialName);
        if (currentAmount < neededAmount) {
          FloatingNotification.showError(
            context,
            l10n.main_forge_insufficient_material(
              _getLocalizedMaterialName(materialName),
              neededAmount,
              currentAmount,
            ),
          );
          return;
        }
      }
    }

    // 消耗所有材料
    for (final entry in materials.entries) {
      final materialName = entry.key;
      final neededAmount = entry.value;

      if (materialName == '灵石') {
        // 扣除灵石
        gameProvider.player!.spiritStones -= neededAmount;
      } else {
        // 扣除制作材料
        for (int i = 0; i < neededAmount; i++) {
          gameProvider.useItem(materialName);
        }
      }
    }

    // 添加制作的武器到装备背包
    _addWeaponToEquipmentInventory(gameProvider, weaponName, displayName);

    // 显示成功消息
    FloatingNotification.showSuccess(
      context,
      l10n.main_forge_success(displayName),
    );

    // 关闭对话框
    Navigator.of(context).pop();
  }

  // 将制作的武器添加到装备背包
  void _addWeaponToEquipmentInventory(
    GameProvider gameProvider,
    String weaponName,
    String displayName,
  ) {
    // 根据武器名称创建对应的装备项
    EquipmentItem weapon;

    switch (weaponName) {
      case '铁剑':
        weapon = EquipmentItem(
          displayName,
          'Attack +15',
          Icons.flash_on,
          Colors.grey,
          1,
          attackBonus: 15,
        );
        break;
      case '钢刀':
        weapon = EquipmentItem(
          displayName,
          'Attack +25',
          Icons.sports_martial_arts,
          Colors.blueGrey,
          2,
          attackBonus: 25,
        );
        break;
      case '法杖':
        weapon = EquipmentItem(
          displayName,
          'Mana +30',
          Icons.auto_awesome,
          Colors.purple,
          3,
          manaBonus: 30,
        );
        break;
      case '护甲':
        weapon = EquipmentItem(
          displayName,
          'Defense +20',
          Icons.shield,
          Colors.brown,
          4,
          defenseBonus: 20,
        );
        break;
      default:
        // 默认创建一个基础武器
        weapon = EquipmentItem(
          displayName,
          'Unknown item',
          Icons.help,
          Colors.grey,
          1,
        );
        break;
    }

    // 添加到装备背包
    gameProvider.addEquipmentToInventory(weapon);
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
    final l10n = AppLocalizations.of(context)!;
    if (seconds <= 0) return l10n.main_breakthrough_time_completed;

    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final secs = (seconds % 60).floor();

    if (hours > 0) {
      return l10n.main_breakthrough_time_hours(hours, minutes, secs);
    } else if (minutes > 0) {
      return l10n.main_breakthrough_time_minutes(minutes, secs);
    } else {
      return l10n.main_breakthrough_time_seconds(secs);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
            l10n.main_breakthrough_time_title,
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
