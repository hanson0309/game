import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cultivation_realm.dart';
import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_progress_bar.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
          '数据统计',
          style: AppTextStyles.h2,
        ),
        backgroundColor: AppColors.primaryMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.goldPrimary,
          labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: '总览'),
            Tab(text: '修炼'),
            Tab(text: '战斗'),
            Tab(text: '成就'),
          ],
        ),
      ),
      body: Consumer2<GameProvider, AchievementService>(
        builder: (context, gameProvider, achievementService, child) {
          final player = gameProvider.player;
          if (player == null) {
            return Center(
              child: Text(
                '暂无数据',
                style: AppTextStyles.body,
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(player, achievementService),
              _buildCultivationTab(player),
              _buildCombatTab(player),
              _buildAchievementTab(achievementService),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab(player, AchievementService achievementService) {
    final totalPower = player.totalPower;
    final achievementStats = achievementService.getAchievementStats();
    final completionRate = achievementStats['total']! > 0 
        ? (achievementStats['completed']! / achievementStats['total']! * 100).toInt()
        : 0;

    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 角色基本信息卡片
          _buildInfoCard(
            '角色信息',
            Icons.person,
            [
              _buildStatRow('角色名称', player.name, AppColors.textPrimary),
              _buildStatRow('当前境界', player.fullRealmName, AppColors.getRealmColor(player.level)),
              _buildStatRow('总战力', _formatNumber(totalPower), AppColors.goldPrimary),
              _buildStatRow('灵石', _formatNumber(player.spiritStones), AppColors.goldLight),
              _buildStatRow('修炼点', _formatNumber(player.cultivationPoints), AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 属性统计卡片
          _buildInfoCard(
            '属性统计',
            Icons.bar_chart,
            [
              _buildStatRow('攻击力', _formatNumber(player.actualAttack.round()), AppColors.flameRed),
              _buildStatRow('防御力', _formatNumber(player.actualDefense.round()), AppColors.spiritBlue),
              _buildStatRow('生命值', '${_formatNumber(player.currentHealth.round())}/${_formatNumber(player.actualMaxHealth.round())}', AppColors.jadeGreen),
              _buildStatRow('法力值', '${_formatNumber(player.currentMana.round())}/${_formatNumber(player.actualMaxMana.round())}', AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 进度统计卡片
          _buildInfoCard(
            '进度统计',
            Icons.trending_up,
            [
              _buildProgressRow('境界进度', player.levelProgress, AppColors.goldPrimary),
              _buildStatRow('总经验值', _formatNumber(player.totalExp), AppColors.goldLight),
              _buildStatRow('当前经验', _formatNumber(player.currentExp), AppColors.jadeGreen),
              _buildStatRow('升级所需', _formatNumber(player.expToNextLevel), AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 成就统计卡片
          _buildInfoCard(
            '成就统计',
            Icons.emoji_events,
            [
              _buildStatRow('成就完成度', '$completionRate%', AppColors.goldPrimary),
              _buildStatRow('已完成成就', '${achievementStats['completed']}/${achievementStats['total']}', AppColors.jadeGreen),
              _buildStatRow('可领取奖励', '${achievementStats['unclaimed']}', AppColors.goldPrimary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCultivationTab(player) {
    final nextRealm = player.nextRealm;
    
    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 境界进度卡片
          _buildInfoCard(
            '境界修炼',
            Icons.self_improvement,
            [
              _buildStatRow('当前境界', player.fullRealmName, AppColors.getRealmColor(player.level)),
              _buildStatRow('当前层数', '第${player.currentLayer}层 / 共${player.currentRealm.layers}层', AppColors.spiritBlue),
              if (nextRealm != null)
                _buildStatRow('下一境界', nextRealm.name, AppColors.getRealmColor(player.level + 1)),
              _buildProgressRow('当前层进度', player.levelProgress, AppColors.goldPrimary),
              _buildStatRow('当前层经验', '${_formatNumber(player.currentExp)} / ${_formatNumber(player.expForCurrentLayer)}', AppColors.goldLight),
              _buildProgressRow('整体境界进度', player.realmProgress, AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 修炼效率卡片
          _buildInfoCard(
            '修炼效率',
            Icons.speed,
            [
              _buildStatRow('经验加成', '${((player.expBonusMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.jadeGreen),
              _buildStatRow('修炼速度', '${((player.cultivationSpeedMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow('生命恢复', '${((player.healthRegenMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.flameRed),
              _buildStatRow('法力恢复', '${((player.manaRegenMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 功法统计卡片
          _buildInfoCard(
            '功法统计',
            Icons.auto_fix_high,
            [
              _buildStatRow('已学功法', '${player.learnedTechniques.length}', AppColors.spiritBlue),
              _buildStatRow('总修炼次数', _formatNumber(player.cultivationPoints), AppColors.goldPrimary),
              if (player.learnedTechniques.isNotEmpty)
                ...player.learnedTechniques.map((lt) =>
                  _buildStatRow(
                    lt.technique?.name ?? '未知功法',
                    '等级 ${lt.level}',
                    AppColors.spiritBlue
                  )
                ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 境界历程卡片
          _buildRealmHistoryCard(player),
        ],
      ),
    );
  }

  Widget _buildCombatTab(player) {
    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 战斗属性卡片
          _buildInfoCard(
            '战斗属性',
            Icons.sports_martial_arts,
            [
              _buildStatRow('总战力', _formatNumber(player.totalPower), AppColors.goldPrimary),
              _buildStatRow('攻击力', _formatNumber(player.actualAttack.round()), AppColors.flameRed),
              _buildStatRow('防御力', _formatNumber(player.actualDefense.round()), AppColors.spiritBlue),
              _buildStatRow('暴击率', '${(player.criticalRate * 100).toStringAsFixed(1)}%', AppColors.goldLight),
              _buildStatRow('暴击伤害', '${(player.criticalDamage * 100).toStringAsFixed(1)}%', AppColors.goldPrimary),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 特殊属性卡片
          _buildInfoCard(
            '特殊属性',
            Icons.shield,
            [
              _buildStatRow('技能伤害', '${(player.skillDamageBonus * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow('伤害减免', '${(player.damageReduction * 100).toStringAsFixed(1)}%', AppColors.jadeGreen),
              _buildStatRow('闪避率', '${(player.dodgeRate * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow('防御加成', '${((player.defenseMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow('生命加成', '${((player.healthMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.flameRed),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 装备统计卡片
          _buildEquipmentStatsCard(player),
        ],
      ),
    );
  }

  Widget _buildAchievementTab(AchievementService achievementService) {
    final stats = achievementService.getAchievementStats();
    final statsByType = achievementService.getAchievementStatsByType();
    
    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 总体成就统计
          _buildInfoCard(
            '成就总览',
            Icons.emoji_events,
            [
              _buildStatRow('总成就数', '${stats['total']}', AppColors.textPrimary),
              _buildStatRow('已完成', '${stats['completed']}', AppColors.jadeGreen),
              _buildStatRow('完成率', '${stats['total']! > 0 ? (stats['completed']! / stats['total']! * 100).toInt() : 0}%', AppColors.goldPrimary),
              _buildStatRow('可领取', '${stats['unclaimed']}', AppColors.goldPrimary),
              _buildStatRow('已领取', '${stats['claimed']}', AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 分类成就统计
          ...statsByType.entries.map((entry) {
            final type = entry.key;
            final typeStats = entry.value;
            final typeName = _getAchievementTypeName(type);
            final typeIcon = _getAchievementTypeIcon(type);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildInfoCard(
                typeName,
                typeIcon,
                [
                  _buildStatRow('总数', '${typeStats['total']}', AppColors.textPrimary),
                  _buildStatRow('已完成', '${typeStats['completed']}', AppColors.jadeGreen),
                  _buildProgressRow(
                    '完成度',
                    typeStats['total']! > 0 ? typeStats['completed']! / typeStats['total']! : 0.0,
                    AppColors.goldPrimary
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingMd,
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
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.goldPrimary, size: 24),
              SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color valueColor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(String label, double progress, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTextStyles.body.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: progress.clamp(0.0, 1.0),
            type: AppProgressBarType.exp,
            height: 6,
            showGlow: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRealmHistoryCard(player) {
    return _buildInfoCard(
      '境界历程',
      Icons.timeline,
      [
        SizedBox(
          height: 200,
          child: ListView.builder(
            itemCount: CultivationRealm.realms.length,
            itemBuilder: (context, index) {
              final realm = CultivationRealm.realms[index];
              final isCurrentRealm = player.level == index;
              final isCompleted = player.level > index;
              
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isCurrentRealm
                        ? [
                            AppColors.goldPrimary.withValues(alpha: 0.3),
                            AppColors.goldPrimary.withValues(alpha: 0.1),
                          ]
                        : isCompleted
                            ? [
                                AppColors.jadeGreen.withValues(alpha: 0.3),
                                AppColors.jadeGreen.withValues(alpha: 0.1),
                              ]
                            : [
                                AppColors.primaryMid.withValues(alpha: 0.3),
                                AppColors.primaryDark.withValues(alpha: 0.5),
                              ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: isCurrentRealm
                        ? AppColors.goldPrimary
                        : isCompleted
                            ? AppColors.jadeGreen
                            : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle
                          : isCurrentRealm
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                      color: isCompleted
                          ? AppColors.jadeGreen
                          : isCurrentRealm
                              ? AppColors.goldPrimary
                              : AppColors.textSecondary,
                      size: 20,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        realm.name,
                        style: AppTextStyles.body.copyWith(
                          color: isCurrentRealm || isCompleted
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: isCurrentRealm ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (isCurrentRealm)
                      Text(
                        '当前',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.goldPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentStatsCard(player) {
    return _buildInfoCard(
      '装备统计',
      Icons.inventory,
      [
        _buildStatRow('已装备', '0/0', AppColors.spiritBlue),
        _buildStatRow('背包物品', '0', AppColors.goldPrimary),
        SizedBox(height: AppSpacing.sm),
        Text(
          '装备系统已禁用',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }


  String _getAchievementTypeName(AchievementType type) {
    switch (type) {
      case AchievementType.cultivation:
        return '修炼成就';
      case AchievementType.combat:
        return '战斗成就';
      case AchievementType.technique:
        return '功法成就';
      case AchievementType.equipment:
        return '装备成就';
      case AchievementType.general:
        return '通用成就';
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

  String _formatNumber(num number) {
    if (number >= 1000000000) {
      return '${(number / 1000000000).toStringAsFixed(1)}B';
    } else if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}
