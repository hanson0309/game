import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_progress_bar.dart';
import '../widgets/common/rarity_badge.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          '成就系统',
          style: AppTextStyles.h2,
        ),
        backgroundColor: AppColors.primaryMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.goldPrimary,
          labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: '全部'),
            Tab(text: '修炼'),
            Tab(text: '战斗'),
            Tab(text: '功法'),
            Tab(text: '装备'),
            Tab(text: '通用'),
          ],
        ),
      ),
      body: Consumer<AchievementService>(
        builder: (context, achievementService, child) {
          return Column(
            children: [
              // 成就统计面板
              _buildStatsPanel(achievementService),
              // 成就列表
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAchievementList(achievementService, null),
                    _buildAchievementList(achievementService, AchievementType.cultivation),
                    _buildAchievementList(achievementService, AchievementType.combat),
                    _buildAchievementList(achievementService, AchievementType.technique),
                    _buildAchievementList(achievementService, AchievementType.equipment),
                    _buildAchievementList(achievementService, AchievementType.general),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsPanel(AchievementService achievementService) {
    final stats = achievementService.getAchievementStats();
    final completionRate = stats['total']! > 0
        ? (stats['completed']! / stats['total']! * 100).toInt()
        : 0;

    return Container(
      margin: AppSpacing.paddingMd,
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.8),
            AppColors.primaryDark.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('总成就', '${stats['total']}', AppColors.spiritBlue),
              _buildStatItem('已完成', '${stats['completed']}', AppColors.jadeGreen),
              _buildStatItem('可领取', '${stats['unclaimed']}', AppColors.goldPrimary),
              _buildStatItem('完成度', '$completionRate%', AppColors.flameRed),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          AppProgressBar(
            value: stats['total']! > 0 ? stats['completed']! / stats['total']! : 0,
            type: AppProgressBarType.exp,
            height: 8,
            showGlow: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.numberLarge.copyWith(
            color: color,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementList(AchievementService achievementService, AchievementType? type) {
    List<PlayerAchievement> achievements;
    
    if (type == null) {
      achievements = achievementService.playerAchievements;
    } else {
      achievements = achievementService.playerAchievements
          .where((pa) => Achievement.getAchievementById(pa.achievementId)?.type == type)
          .toList();
    }

    // 按完成状态和稀有度排序
    achievements.sort((a, b) {
      // 未完成的排在前面
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      
      // 可领取奖励的排在最前面
      if (a.isCompleted && b.isCompleted) {
        if (a.isRewardClaimed != b.isRewardClaimed) {
          return a.isRewardClaimed ? 1 : -1;
        }
      }
      
      // 按稀有度排序
      final aRarity = Achievement.getAchievementById(a.achievementId)?.rarity.index ?? 0;
      final bRarity = Achievement.getAchievementById(b.achievementId)?.rarity.index ?? 0;
      return bRarity.compareTo(aRarity);
    });

    return ListView.builder(
      padding: AppSpacing.paddingMd,
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final playerAchievement = achievements[index];
        final achievement = Achievement.getAchievementById(playerAchievement.achievementId);

        if (achievement == null) return const SizedBox.shrink();

        return _buildAchievementCard(playerAchievement, achievement);
      },
    );
  }

  Widget _buildAchievementCard(PlayerAchievement playerAchievement, Achievement achievement) {
    final isCompleted = playerAchievement.isCompleted;
    final canClaimReward = isCompleted && !playerAchievement.isRewardClaimed;

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.6),
            AppColors.primaryDark.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(
          color: canClaimReward
              ? AppColors.goldPrimary
              : isCompleted
                  ? AppColors.jadeGreen.withValues(alpha: 0.5)
                  : AppColors.border,
          width: canClaimReward ? 2 : 1,
        ),
        boxShadow: canClaimReward ? AppShadows.goldGlow : AppShadows.small,
      ),
      child: ListTile(
        contentPadding: AppSpacing.paddingMd,
        leading: _buildAchievementIcon(achievement, isCompleted),
        title: Row(
          children: [
            Expanded(
              child: Text(
                achievement.name,
                style: AppTextStyles.body.copyWith(
                  color: isCompleted ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            RarityBadge(
              rarity: _mapAchievementRarityToString(achievement.rarity),
              size: RarityBadgeSize.small,
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: AppSpacing.xs),
            Text(
              achievement.description,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            _buildProgressBar(playerAchievement, achievement),
            SizedBox(height: AppSpacing.sm),
            _buildRewardInfo(achievement),
          ],
        ),
        trailing: canClaimReward
            ? SizedBox(
                width: 60,
                child: AppButton(
                  onPressed: () {
                    AudioService().playCoinsSound();
                    _claimReward(playerAchievement.achievementId);
                  },
                  type: AppButtonType.primary,
                  text: '领取',
                  size: AppButtonSize.small,
                ),
              )
            : isCompleted
                ? Icon(Icons.check_circle, color: AppColors.jadeGreen)
                : null,
      ),
    );
  }

  Widget _buildAchievementIcon(Achievement achievement, bool isCompleted) {
    final rarityColor = AppColors.getRarityColor(_mapAchievementRarityToString(achievement.rarity));

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            rarityColor.withValues(alpha: 0.3),
            rarityColor.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: rarityColor,
          width: 2,
        ),
        boxShadow: isCompleted ? [
          BoxShadow(
            color: rarityColor.withValues(alpha: 0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ] : null,
      ),
      child: Icon(
        _getAchievementTypeIcon(achievement.type),
        color: isCompleted ? rarityColor : AppColors.textSecondary,
        size: 24,
      ),
    );
  }

  Widget _buildRarityBadge(AchievementRarity rarity) {
    final rarityColor = AppColors.getRarityColor(_mapAchievementRarityToString(rarity));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: rarityColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rarityColor),
      ),
      child: Text(
        _getRarityName(rarity),
        style: TextStyle(
          color: rarityColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProgressBar(PlayerAchievement playerAchievement, Achievement achievement) {
    final progress = playerAchievement.progressPercentage;
    final current = playerAchievement.currentProgress;
    final target = achievement.targetValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '进度: $current / $target',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        AppProgressBar(
          value: progress,
          type: playerAchievement.isCompleted
              ? AppProgressBarType.exp
              : AppProgressBarType.primary,
          height: 6,
          showGlow: playerAchievement.isCompleted,
        ),
      ],
    );
  }

  Widget _buildRewardInfo(Achievement achievement) {
    final rewards = achievement.rewards;
    final rewardTexts = <String>[];

    if (rewards.containsKey('spiritStones')) {
      rewardTexts.add('灵石 +${rewards['spiritStones']}');
    }
    if (rewards.containsKey('cultivationPoints')) {
      rewardTexts.add('修炼点 +${rewards['cultivationPoints']}');
    }

    return Text(
      '奖励: ${rewardTexts.join(', ')}',
      style: AppTextStyles.caption.copyWith(
        color: AppColors.goldPrimary,
      ),
    );
  }

  String _mapAchievementRarityToString(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return '普通';
      case AchievementRarity.rare:
        return '稀有';
      case AchievementRarity.epic:
        return '史诗';
      case AchievementRarity.legendary:
        return '传说';
    }
  }

  String _getRarityName(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return '普通';
      case AchievementRarity.rare:
        return '稀有';
      case AchievementRarity.epic:
        return '史诗';
      case AchievementRarity.legendary:
        return '传说';
    }
  }

  IconData _getAchievementTypeIcon(AchievementType type) {
    switch (type) {
      case AchievementType.cultivation:
        return Icons.self_improvement;
      case AchievementType.combat:
        return Icons.sports_martial_arts;
      case AchievementType.technique:
        return Icons.auto_fix_high;
      case AchievementType.equipment:
        return Icons.shield;
      case AchievementType.general:
        return Icons.star;
    }
  }

  void _claimReward(String achievementId) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final achievementService = Provider.of<AchievementService>(context, listen: false);
    
    if (gameProvider.player != null) {
      final rewards = achievementService.claimAchievementReward(achievementId, gameProvider.player!);
      
      if (rewards != null) {
        // 保存游戏数据
        gameProvider.saveGameData();
        
        // 显示奖励提示
        _showRewardNotification(rewards);
      }
    }
  }

  void _showRewardNotification(Map<String, dynamic> rewards) {
    // 构建奖励消息
    final List<String> rewardMessages = [];
    
    rewards.forEach((key, value) {
      String rewardName;
      switch (key) {
        case 'spiritStones':
          rewardName = '灵石';
          break;
        case 'cultivationPoints':
          rewardName = '修炼点';
          break;
        default:
          rewardName = key;
      }
      rewardMessages.add('$rewardName +$value');
    });
    
    // 显示浮动通知
    FloatingNotification.showReward(
      context,
      '🎉 成就奖励：${rewardMessages.join('，')}',
    );
  }
}
