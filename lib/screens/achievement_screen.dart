import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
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
import '../utils/model_localizations.dart';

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
    final l10n = AppLocalizations.of(context)!;

    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          l10n.achievement_title,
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
          tabs: [
            Tab(text: l10n.achievement_tab_all),
            Tab(text: l10n.achievement_tab_cultivation),
            Tab(text: l10n.achievement_tab_combat),
            Tab(text: l10n.achievement_tab_technique),
            Tab(text: l10n.achievement_tab_equipment),
            Tab(text: l10n.achievement_tab_general),
          ],
        ),
      ),
      body: Consumer<AchievementService>(
        builder: (context, achievementService, child) {
          return Column(
            children: [
              // 成就统计面板
              _buildStatsPanel(context, achievementService),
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

  Widget _buildStatsPanel(BuildContext context, AchievementService achievementService) {
    final l10n = AppLocalizations.of(context)!;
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
              _buildStatItem(l10n.achievement_stat_total, '${stats['total']}', AppColors.spiritBlue),
              _buildStatItem(l10n.achievement_stat_completed, '${stats['completed']}', AppColors.jadeGreen),
              _buildStatItem(l10n.achievement_stat_unclaimed, '${stats['unclaimed']}', AppColors.goldPrimary),
              _buildStatItem(l10n.achievement_stat_completion, '$completionRate%', AppColors.flameRed),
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

        return _buildAchievementCard(context, playerAchievement, achievement);
      },
    );
  }

  Widget _buildAchievementCard(BuildContext context, PlayerAchievement playerAchievement, Achievement achievement) {
    final l10n = AppLocalizations.of(context)!;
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
        leading: _buildAchievementIcon(context, achievement, isCompleted),
        title: Row(
          children: [
            Expanded(
              child: Text(
                achievement.getName(l10n),
                style: AppTextStyles.body.copyWith(
                  color: isCompleted ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            RarityBadge(
              rarity: _mapAchievementRarityToString(context, achievement.rarity),
              size: RarityBadgeSize.small,
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: AppSpacing.xs),
            Text(
              achievement.getDescription(l10n),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            _buildProgressBar(context, playerAchievement, achievement),
            SizedBox(height: AppSpacing.sm),
            _buildRewardInfo(context, achievement),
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
                  text: l10n.achievement_claim_button,
                  size: AppButtonSize.small,
                ),
              )
            : isCompleted
                ? Icon(Icons.check_circle, color: AppColors.jadeGreen)
                : null,
      ),
    );
  }

  Widget _buildAchievementIcon(BuildContext context, Achievement achievement, bool isCompleted) {
    final rarityColor = AppColors.getRarityColor(_mapAchievementRarityToString(context, achievement.rarity));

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

  Widget _buildRarityBadge(BuildContext context, AchievementRarity rarity) {
    final rarityColor = AppColors.getRarityColor(_mapAchievementRarityToString(context, rarity));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: rarityColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rarityColor),
      ),
      child: Text(
        _getRarityName(context, rarity),
        style: TextStyle(
          color: rarityColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, PlayerAchievement playerAchievement, Achievement achievement) {
    final l10n = AppLocalizations.of(context)!;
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
              l10n.achievement_progress(current, target),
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

  Widget _buildRewardInfo(BuildContext context, Achievement achievement) {
    final l10n = AppLocalizations.of(context)!;
    final rewards = achievement.rewards;
    final rewardTexts = <String>[];

    if (rewards.containsKey('spiritStones')) {
      rewardTexts.add(l10n.achievement_reward_spirit_stones(rewards['spiritStones']!));
    }
    if (rewards.containsKey('cultivationPoints')) {
      rewardTexts.add(l10n.achievement_reward_cultivation_points(rewards['cultivationPoints']!));
    }

    return Text(
      l10n.achievement_reward_label(rewardTexts.join(', ')),
      style: AppTextStyles.caption.copyWith(
        color: AppColors.goldPrimary,
      ),
    );
  }

  String _mapAchievementRarityToString(BuildContext context, AchievementRarity rarity) {
    final l10n = AppLocalizations.of(context)!;
    switch (rarity) {
      case AchievementRarity.common:
        return l10n.achievement_rarity_common;
      case AchievementRarity.rare:
        return l10n.achievement_rarity_rare;
      case AchievementRarity.epic:
        return l10n.achievement_rarity_epic;
      case AchievementRarity.legendary:
        return l10n.achievement_rarity_legendary;
    }
  }

  String _getRarityName(BuildContext context, AchievementRarity rarity) {
    final l10n = AppLocalizations.of(context)!;
    switch (rarity) {
      case AchievementRarity.common:
        return l10n.achievement_rarity_common;
      case AchievementRarity.rare:
        return l10n.achievement_rarity_rare;
      case AchievementRarity.epic:
        return l10n.achievement_rarity_epic;
      case AchievementRarity.legendary:
        return l10n.achievement_rarity_legendary;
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
    final l10n = AppLocalizations.of(context)!;
    // 构建奖励消息
    final List<String> rewardMessages = [];

    rewards.forEach((key, value) {
      String rewardName;
      switch (key) {
        case 'spiritStones':
          rewardName = l10n.achievement_reward_name_spirit_stones;
          break;
        case 'cultivationPoints':
          rewardName = l10n.achievement_reward_name_cultivation_points;
          break;
        default:
          rewardName = key;
      }
      rewardMessages.add('$rewardName +$value');
    });

    // 显示浮动通知
    FloatingNotification.showReward(
      context,
      l10n.achievement_reward_claimed(rewardMessages.join(', ')),
    );
  }
}
