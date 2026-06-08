import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/boss_service.dart';
import '../services/socket_service.dart';
import '../providers/game_provider.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_progress_bar.dart';
import '../utils/model_localizations.dart';

class BossRoomScreen extends StatefulWidget {
  final bool embedded;

  const BossRoomScreen({super.key, this.embedded = false});

  @override
  State<BossRoomScreen> createState() => _BossRoomScreenState();
}

class _BossRoomScreenState extends State<BossRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bossService = context.read<BossService>();
      final socketService = context.read<SocketService>();
      final gameProvider = context.read<GameProvider>();

      // 绑定世界Boss相关回调
      socketService.onBossState = bossService.handleBossState;
      socketService.onBossDefeated = bossService.handleBossDefeated;
      socketService.onBossRespawned = bossService.handleBossRespawned;
      socketService.onBossAttack = (data) {
        bossService.handleBossAttack(data, gameProvider);
      };
      socketService.onBossReward = (data) {
        bossService.handleBossReward(data, gameProvider);
      };

      // 加入Boss房间
      bossService.joinBossRoom(socketService, gameProvider);
    });
  }

  @override
  void dispose() {
    try {
      final bossService = context.read<BossService>();
      final socketService = context.read<SocketService>();
      bossService.leaveBossRoom(socketService);
      socketService.onBossState = null;
      socketService.onBossDefeated = null;
      socketService.onBossRespawned = null;
      socketService.onBossAttack = null;
      socketService.onBossReward = null;
    } catch (_) {
      // ignore
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final body = _buildBody();
    if (widget.embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.boss_room_title, style: AppTextStyles.h2),
        backgroundColor: AppColors.primaryMid,
      ),
      body: body,
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.3),
            AppColors.primaryDark,
          ],
        ),
      ),
      child: Consumer2<BossService, GameProvider>(
        builder: (context, bossService, gameProvider, child) {
          final player = gameProvider.player;
          if (player == null) {
            return Center(
              child: Text(
                l10n.boss_room_no_character,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBossInfo(bossService),
                SizedBox(height: AppSpacing.md),
                _buildPlayerInfo(player, gameProvider),
                SizedBox(height: AppSpacing.md),
                _buildControls(bossService),
                SizedBox(height: AppSpacing.md),
                Text(l10n.boss_room_damage_ranking, style: AppTextStyles.h3),
                SizedBox(height: AppSpacing.xs),
                Expanded(child: _buildRankingList(bossService)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBossInfo(BossService bossService) {
    final l10n = AppLocalizations.of(context)!;
    final hpPercent = bossService.bossHpPercent.clamp(0.0, 1.0);
    final name = _getLocalizedBossName(bossService, l10n);

    String statusText;
    Color statusColor;
    if (!bossService.isBossAlive && bossService.nextRespawnAt != null) {
      statusText = l10n.boss_room_status_defeated;
      statusColor = AppColors.textSecondary;
    } else if (!bossService.isBossAlive) {
      statusText = l10n.boss_room_status_not_spawned;
      statusColor = AppColors.textSecondary;
    } else {
      statusText = l10n.boss_room_status_fighting;
      statusColor = AppColors.flameRed;
    }

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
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
          color: AppColors.flameRed.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.flameRed.withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: AppTextStyles.h2.copyWith(color: AppColors.flameRed),
              ),
              Text(
                'Lv.${bossService.bossLevel}',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.goldPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.card,
            child: Image.asset(
              'assets/images/boss/boss1.png',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: hpPercent > 0 ? hpPercent : 0.0,
            type: AppProgressBarType.health,
            height: 20,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            '${bossService.bossHp.toStringAsFixed(0)} / ${bossService.bossMaxHp.toStringAsFixed(0)}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            statusText,
            style: AppTextStyles.caption.copyWith(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _getLocalizedBossName(BossService bossService, AppLocalizations l10n) {
    final rawName = bossService.bossName.trim();
    if (bossService.bossId == 'world_boss_1' || rawName == '上古魔龙') {
      return l10n.boss_room_world_boss_1;
    }
    return rawName.isNotEmpty ? rawName : l10n.boss_room_unknown_boss;
  }

  Widget _buildPlayerInfo(Player player, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final maxHealth =
        player.actualMaxHealth + gameProvider.equipmentHealthBonus;
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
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
          Text(l10n.boss_room_my_status, style: AppTextStyles.h3),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.boss_room_health(
              player.currentHealth.toStringAsFixed(0),
              maxHealth.toStringAsFixed(0),
            ),
            style: AppTextStyles.body,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.boss_room_realm(player.getLocalizedFullRealmName(l10n)),
            style: AppTextStyles.body.copyWith(color: AppColors.goldPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BossService bossService) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: AppButton(
            onPressed: bossService.isBossAlive
                ? () {
                    final socketService = context.read<SocketService>();
                    bossService.sendAttack(socketService);
                  }
                : null,
            type: AppButtonType.danger,
            text: l10n.boss_room_attack_button,
            icon: Icons.flash_on,
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryMid.withValues(alpha: 0.6),
                  AppColors.primaryDark.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: AppRadius.button,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.boss_room_auto_attack, style: AppTextStyles.body),
                Switch(
                  value: bossService.isAutoAttacking,
                  activeTrackColor: AppColors.goldPrimary.withValues(
                    alpha: 0.5,
                  ),
                  activeThumbColor: AppColors.goldPrimary,
                  onChanged: bossService.isBossAlive
                      ? (_) {
                          final socketService = context.read<SocketService>();
                          bossService.toggleAutoAttack(socketService);
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankingList(BossService bossService) {
    final l10n = AppLocalizations.of(context)!;
    final ranking = bossService.ranking;
    if (ranking.isEmpty) {
      return Center(
        child: Text(
          l10n.boss_room_no_damage_data,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      itemCount: ranking.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, index) {
        final entry = ranking[index];
        final rank = entry.rank;

        Color rankColor = AppColors.textSecondary;
        if (rank == 1) {
          rankColor = AppColors.goldPrimary;
        } else if (rank == 2) {
          rankColor = AppColors.textSecondary;
        } else if (rank == 3) {
          rankColor = AppColors.rarityUncommon;
        }

        return Container(
          margin: EdgeInsets.only(bottom: AppSpacing.xs),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryMid.withValues(alpha: 0.4),
                AppColors.primaryDark.withValues(alpha: 0.6),
              ],
            ),
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
            boxShadow: rank <= 3
                ? [
                    BoxShadow(
                      color: rankColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: rankColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '#$rank',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(entry.name, style: AppTextStyles.body),
            trailing: Text(
              '${entry.damage}',
              style: AppTextStyles.body.copyWith(
                color: AppColors.flameRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}
