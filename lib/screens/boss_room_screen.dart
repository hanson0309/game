import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/boss_service.dart';
import '../services/socket_service.dart';
import '../providers/game_provider.dart';

class BossRoomScreen extends StatefulWidget {
  const BossRoomScreen({super.key});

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('世界Boss房间'),
      ),
      body: Consumer2<BossService, GameProvider>(
        builder: (context, bossService, gameProvider, child) {
          final player = gameProvider.player;
          if (player == null) {
            return const Center(child: Text('请先创建或加载角色')); 
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBossInfo(bossService),
                const SizedBox(height: 16),
                _buildPlayerInfo(player, gameProvider),
                const SizedBox(height: 16),
                _buildControls(bossService),
                const SizedBox(height: 16),
                const Text(
                  '伤害排行',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _buildRankingList(bossService),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBossInfo(BossService bossService) {
    final hpPercent = bossService.bossHpPercent.clamp(0.0, 1.0);
    final name = bossService.bossName.isNotEmpty ? bossService.bossName : '未知Boss';

    String statusText;
    if (!bossService.isBossAlive && bossService.nextRespawnAt != null) {
      statusText = '已被击败，等待刷新';
    } else if (!bossService.isBossAlive) {
      statusText = 'Boss未出现';
    } else {
      statusText = '战斗中';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text('Lv.${bossService.bossLevel}'),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/boss/boss1.png',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: hpPercent > 0 ? hpPercent : 0.0,
            ),
            const SizedBox(height: 4),
            Text(
              '${bossService.bossHp.toStringAsFixed(0)} / ${bossService.bossMaxHp.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              statusText,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerInfo(player, GameProvider gameProvider) {
    final maxHealth = player.actualMaxHealth + gameProvider.equipmentHealthBonus;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '我的状态',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('生命: ${player.currentHealth.toStringAsFixed(0)} / ${maxHealth.toStringAsFixed(0)}'),
            const SizedBox(height: 4),
            Text('境界: ${player.fullRealmName}'),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(BossService bossService) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: bossService.isBossAlive
                ? () {
                    final socketService = context.read<SocketService>();
                    bossService.sendAttack(socketService);
                  }
                : null,
            child: const Text('攻击Boss'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('自动攻击'),
              Switch(
                value: bossService.isAutoAttacking,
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
      ],
    );
  }

  Widget _buildRankingList(BossService bossService) {
    final ranking = bossService.ranking;
    if (ranking.isEmpty) {
      return const Center(
        child: Text('暂时没有伤害数据'),
      );
    }

    return ListView.separated(
      itemCount: ranking.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final entry = ranking[index];
        return ListTile(
          leading: Text('#${entry.rank}'),
          title: Text(entry.name),
          trailing: Text('${entry.damage}'),
        );
      },
    );
  }
}
