import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cultivation_realm.dart';
import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_progress_bar.dart';
import '../l10n/app_localizations.dart';
import '../utils/model_localizations.dart';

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
    final l10n = AppLocalizations.of(context)!;
    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          l10n.statistics_title,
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
          tabs: [
            Tab(text: l10n.statistics_tab_overview),
            Tab(text: l10n.statistics_tab_cultivation),
            Tab(text: l10n.statistics_tab_combat),
            Tab(text: l10n.statistics_tab_achievement),
          ],
        ),
      ),
      body: Consumer2<GameProvider, AchievementService>(
        builder: (context, gameProvider, achievementService, child) {
          final player = gameProvider.player;
          if (player == null) {
            return Center(
              child: Text(
                l10n.statistics_no_data,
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
    final l10n = AppLocalizations.of(context)!;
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
            l10n.statistics_character_info,
            Icons.person,
            [
              _buildStatRow(l10n.statistics_character_name, player.name, AppColors.textPrimary),
              _buildStatRow(l10n.statistics_current_realm, player.getLocalizedFullRealmName(l10n), AppColors.getRealmColor(player.level)),
              _buildStatRow(l10n.statistics_total_power, _formatNumber(totalPower), AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_spirit_stones, _formatNumber(player.spiritStones), AppColors.goldLight),
              _buildStatRow(l10n.statistics_cultivation_points, _formatNumber(player.cultivationPoints), AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 属性统计卡片
          _buildInfoCard(
            l10n.statistics_attributes,
            Icons.bar_chart,
            [
              _buildStatRow(l10n.statistics_attack, _formatNumber(player.actualAttack.round()), AppColors.flameRed),
              _buildStatRow(l10n.statistics_defense, _formatNumber(player.actualDefense.round()), AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_health, '${_formatNumber(player.currentHealth.round())}/${_formatNumber(player.actualMaxHealth.round())}', AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_mana, '${_formatNumber(player.currentMana.round())}/${_formatNumber(player.actualMaxMana.round())}', AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 进度统计卡片
          _buildInfoCard(
            l10n.statistics_progress,
            Icons.trending_up,
            [
              _buildProgressRow(l10n.statistics_realm_progress, player.levelProgress, AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_total_exp, _formatNumber(player.totalExp), AppColors.goldLight),
              _buildStatRow(l10n.statistics_current_exp, _formatNumber(player.currentExp), AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_exp_needed, _formatNumber(player.expToNextLevel), AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 成就统计卡片
          _buildInfoCard(
            l10n.statistics_achievement_stats,
            Icons.emoji_events,
            [
              _buildStatRow(l10n.statistics_achievement_completion, '$completionRate%', AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_achievements_completed, '${achievementStats['completed']}/${achievementStats['total']}', AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_rewards_available, '${achievementStats['unclaimed']}', AppColors.goldPrimary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCultivationTab(player) {
    final l10n = AppLocalizations.of(context)!;
    final nextRealm = player.nextRealm;

    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 境界进度卡片
          _buildInfoCard(
            l10n.statistics_realm_cultivation,
            Icons.self_improvement,
            [
              _buildStatRow(l10n.statistics_current_realm, player.getLocalizedFullRealmName(l10n), AppColors.getRealmColor(player.level)),
              _buildStatRow(l10n.statistics_current_layer, l10n.statistics_layer_format(player.currentLayer, player.currentRealm.layers), AppColors.spiritBlue),
              if (nextRealm != null)
                _buildStatRow(l10n.statistics_next_realm, nextRealm.getLocalizedName(l10n), AppColors.getRealmColor(player.level + 1)),
              _buildProgressRow(l10n.statistics_layer_progress, player.levelProgress, AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_layer_exp, '${_formatNumber(player.currentExp)} / ${_formatNumber(player.expForCurrentLayer)}', AppColors.goldLight),
              _buildProgressRow(l10n.statistics_overall_realm_progress, player.realmProgress, AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 修炼效率卡片
          _buildInfoCard(
            l10n.statistics_cultivation_efficiency,
            Icons.speed,
            [
              _buildStatRow(l10n.statistics_exp_bonus, '${((player.expBonusMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_cultivation_speed, '${((player.cultivationSpeedMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_health_regen, '${((player.healthRegenMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.flameRed),
              _buildStatRow(l10n.statistics_mana_regen, '${((player.manaRegenMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 功法统计卡片
          _buildInfoCard(
            l10n.statistics_technique_stats,
            Icons.auto_fix_high,
            [
              _buildStatRow(l10n.statistics_learned_techniques, '${player.learnedTechniques.length}', AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_total_cultivation_count, _formatNumber(player.cultivationPoints), AppColors.goldPrimary),
              if (player.learnedTechniques.isNotEmpty)
                ...player.learnedTechniques.map((lt) =>
                  _buildStatRow(
                    lt.technique?.name ?? l10n.statistics_unknown_technique,
                    l10n.statistics_level_format(lt.level),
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
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 战斗属性卡片
          _buildInfoCard(
            l10n.statistics_combat_attributes,
            Icons.sports_martial_arts,
            [
              _buildStatRow(l10n.statistics_total_power, _formatNumber(player.totalPower), AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_attack, _formatNumber(player.actualAttack.round()), AppColors.flameRed),
              _buildStatRow(l10n.statistics_defense, _formatNumber(player.actualDefense.round()), AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_critical_rate, '${(player.criticalRate * 100).toStringAsFixed(1)}%', AppColors.goldLight),
              _buildStatRow(l10n.statistics_critical_damage, '${(player.criticalDamage * 100).toStringAsFixed(1)}%', AppColors.goldPrimary),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          // 特殊属性卡片
          _buildInfoCard(
            l10n.statistics_special_attributes,
            Icons.shield,
            [
              _buildStatRow(l10n.statistics_skill_damage, '${(player.skillDamageBonus * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_damage_reduction, '${(player.damageReduction * 100).toStringAsFixed(1)}%', AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_dodge_rate, '${(player.dodgeRate * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_defense_bonus, '${((player.defenseMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.spiritBlue),
              _buildStatRow(l10n.statistics_health_bonus, '${((player.healthMultiplier - 1) * 100).toStringAsFixed(1)}%', AppColors.flameRed),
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
    final l10n = AppLocalizations.of(context)!;
    final stats = achievementService.getAchievementStats();
    final statsByType = achievementService.getAchievementStatsByType();

    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // 总体成就统计
          _buildInfoCard(
            l10n.statistics_achievement_overview,
            Icons.emoji_events,
            [
              _buildStatRow(l10n.statistics_total_achievements, '${stats['total']}', AppColors.textPrimary),
              _buildStatRow(l10n.statistics_completed, '${stats['completed']}', AppColors.jadeGreen),
              _buildStatRow(l10n.statistics_completion_rate, '${stats['total']! > 0 ? (stats['completed']! / stats['total']! * 100).toInt() : 0}%', AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_claimable, '${stats['unclaimed']}', AppColors.goldPrimary),
              _buildStatRow(l10n.statistics_claimed, '${stats['claimed']}', AppColors.spiritBlue),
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
                  _buildStatRow(l10n.statistics_total_count, '${typeStats['total']}', AppColors.textPrimary),
                  _buildStatRow(l10n.statistics_completed, '${typeStats['completed']}', AppColors.jadeGreen),
                  _buildProgressRow(
                    l10n.statistics_completion_degree,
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
    final l10n = AppLocalizations.of(context)!;
    return _buildInfoCard(
      l10n.statistics_realm_history,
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
                        realm.getLocalizedName(l10n),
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
                        l10n.statistics_current_badge,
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
    final l10n = AppLocalizations.of(context)!;
    return _buildInfoCard(
      l10n.statistics_equipment_stats,
      Icons.inventory,
      [
        _buildStatRow(l10n.statistics_equipped, '0/0', AppColors.spiritBlue),
        _buildStatRow(l10n.statistics_inventory_items, '0', AppColors.goldPrimary),
        SizedBox(height: AppSpacing.sm),
        Text(
          l10n.statistics_equipment_disabled,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }


  String _getAchievementTypeName(AchievementType type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case AchievementType.cultivation:
        return l10n.statistics_achievement_cultivation;
      case AchievementType.combat:
        return l10n.statistics_achievement_combat;
      case AchievementType.technique:
        return l10n.statistics_achievement_technique;
      case AchievementType.equipment:
        return l10n.statistics_achievement_equipment;
      case AchievementType.general:
        return l10n.statistics_achievement_general;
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
