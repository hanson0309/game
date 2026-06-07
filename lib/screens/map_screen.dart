import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/map_area.dart';
import '../services/map_service.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';
import '../providers/game_provider.dart';
import '../widgets/joystick.dart';
import '../widgets/death_effect.dart';
import '../widgets/skill_effects.dart';
import '../widgets/loot_collection_effect.dart';
import '../widgets/map_enemy_sprite.dart';
import '../widgets/stable_character_animator.dart';
import '../models/skill.dart';
import '../theme/app_theme.dart';
import '../utils/game_icons.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String? _selectedAreaId;
  bool _requestedEnterArea = false;
  Offset _cameraPosition = Offset.zero;
  bool _manualCameraControl = false;
  bool _skillsExpanded = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final gameProvider = context.read<GameProvider>();
      final mapService = context.read<MapService>();
      final socketService = context.read<SocketService>();
      final apiService = ApiService();

      // Set player first
      mapService.setPlayer(gameProvider.player!);

      // Get player ID and name from API service
      final playerId = await apiService.getCloudPlayerId();
      final playerName = await apiService.getPlayerName();

      debugPrint('🎮 MapScreen: playerId=$playerId, playerName=$playerName');

      if (playerId != null && playerName != null) {
        mapService.setPlayerInfo(playerId, playerName);
      }

      // Connect socket service for multiplayer
      mapService.setSocketService(socketService);

      // 设置战利品拾取回调
      mapService.onItemPickup = (itemName, amount) {
        gameProvider.addItemToInventory(itemName, amount);
      };
      mapService.onEquipmentPickup = (equipment) {
        gameProvider.addEquipmentToInventory(equipment);
      };
      mapService.onMaterialPickup = (materialId, amount) {
        gameProvider.player?.addMaterial(materialId, amount);
        gameProvider.saveGameData(); // 立即保存数据
        gameProvider.notifyListeners();
      };

      if (mapService.currentArea == null) {
        _selectedAreaId = 'newbie_forest';
        mapService.enterArea(_selectedAreaId!);
      }

    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<MapService, GameProvider>(
      builder: (context, mapService, gameProvider, child) {
        if (mapService.currentArea == null) {
          if (!_requestedEnterArea) {
            _requestedEnterArea = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              if (mapService.currentArea != null) return;
              _selectedAreaId = 'newbie_forest';
              mapService.enterArea('newbie_forest');
            });
          }
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            _buildMapView(mapService, gameProvider),
            _buildControls(mapService, gameProvider),
          ],
        );
      },
    );
  }

  Widget _buildMapView(MapService mapService, GameProvider gameProvider) {
    final area = mapService.currentArea!;
    final screenSize = MediaQuery.of(context).size;

    // 限制相机位置在地图范围内（不显示图片外的区域）
    final minCameraX = 0.0;
    final maxCameraX = (area.width - screenSize.width).clamp(0.0, double.infinity);
    final minCameraY = 0.0;
    final maxCameraY = (area.height - screenSize.height).clamp(0.0, double.infinity);

    // 计算当前帧的相机位置
    Offset currentCameraPosition = _cameraPosition;

    if (!_manualCameraControl) {
      // 自动跟随模式：确保玩家始终在屏幕内
      const edgeMargin = 100.0; // 距离屏幕边缘的安全距离

      // 计算理想的相机位置（让玩家在死区内）
      double idealCameraX = currentCameraPosition.dx;
      double idealCameraY = currentCameraPosition.dy;

      final playerScreenX = mapService.playerPosition.x - currentCameraPosition.dx;
      final playerScreenY = mapService.playerPosition.y - currentCameraPosition.dy;

      // 检查是否需要移动相机
      if (playerScreenX < edgeMargin) {
        idealCameraX = mapService.playerPosition.x - edgeMargin;
      } else if (playerScreenX > screenSize.width - edgeMargin) {
        idealCameraX = mapService.playerPosition.x - (screenSize.width - edgeMargin);
      }

      if (playerScreenY < edgeMargin) {
        idealCameraY = mapService.playerPosition.y - edgeMargin;
      } else if (playerScreenY > screenSize.height - edgeMargin) {
        idealCameraY = mapService.playerPosition.y - (screenSize.height - edgeMargin);
      }

      // 限制相机位置
      idealCameraX = idealCameraX.clamp(minCameraX, maxCameraX);
      idealCameraY = idealCameraY.clamp(minCameraY, maxCameraY);

      // 再次检查玩家是否在屏幕内（处理地图边缘情况）
      final finalPlayerScreenX = mapService.playerPosition.x - idealCameraX;
      final finalPlayerScreenY = mapService.playerPosition.y - idealCameraY;

      // 如果玩家仍然超出屏幕，强制调整相机让玩家可见
      if (finalPlayerScreenX < 0) {
        idealCameraX = mapService.playerPosition.x;
      } else if (finalPlayerScreenX > screenSize.width) {
        idealCameraX = mapService.playerPosition.x - screenSize.width;
      }

      if (finalPlayerScreenY < 0) {
        idealCameraY = mapService.playerPosition.y;
      } else if (finalPlayerScreenY > screenSize.height) {
        idealCameraY = mapService.playerPosition.y - screenSize.height;
      }

      // 最终限制
      currentCameraPosition = Offset(
        idealCameraX.clamp(minCameraX, maxCameraX),
        idealCameraY.clamp(minCameraY, maxCameraY),
      );

      // 如果相机位置改变了，在下一帧更新状态
      if (currentCameraPosition != _cameraPosition) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _cameraPosition = currentCameraPosition;
            });
          }
        });
      }
    } else {
      // 手动控制模式：只限制相机不超出地图
      currentCameraPosition = Offset(
        currentCameraPosition.dx.clamp(minCameraX, maxCameraX),
        currentCameraPosition.dy.clamp(minCameraY, maxCameraY),
      );
    }

    final offsetX = -currentCameraPosition.dx;
    final offsetY = -currentCameraPosition.dy;

    return Container(
      color: Colors.black,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _manualCameraControl = true;
            _cameraPosition -= details.delta;
          });
        },
        child: ClipRect(
          child: SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Transform.translate(
                  offset: Offset(offsetX, offsetY),
                  child: SizedBox(
                    width: area.width,
                    height: area.height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                    // 背景图片
                    Positioned(
                      left: 0,
                      top: 0,
                      width: area.width,
                      height: area.height,
                      child: Image.asset(
                        'assets/images/map/map.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      left: mapService.playerPosition.x - 35,
                      top: mapService.playerPosition.y + 55,
                      child: Container(
                        width: 70,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade800,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (gameProvider.player!.currentHealth / gameProvider.player!.actualMaxHealth).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: mapService.playerPosition.x - 50,
                      top: mapService.playerPosition.y - 50,
                      child: _ShakeWidget(
                        shaking: mapService.playerShaking,
                        child: StableCharacterAnimator(
                          state: mapService.playerDead
                              ? CharacterAnimState.death
                              : mapService.isPlayerAttacking
                                  ? CharacterAnimState.attack
                                  : mapService.isPlayerHurt
                                      ? CharacterAnimState.hurt
                                      : mapService.isPlayerMoving
                                          ? CharacterAnimState.walk
                                          : CharacterAnimState.idle,
                          width: 100,
                          height: 100,
                        ),
                      ),
                    ),
                    ...mapService.enemies.expand(
                      (enemy) {
                        final currentHealth = enemy.currentHealth;
                        final maxHealth = enemy.maxHealth;
                        final isBeingAttacked = mapService.inCombatWithEnemyId == enemy.id;
                        final distanceToPlayer = sqrt(enemy.position.distanceTo(mapService.playerPosition));

                        return [
                          // 敌人检测范围（调试用，半透明）
                          if (distanceToPlayer <= 250)
                            Positioned(
                              left: enemy.position.x - 250,
                              top: enemy.position.y - 250,
                              child: Container(
                                width: 500,
                                height: 500,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.orange.withOpacity(0.15), width: 1),
                                ),
                              ),
                            ),
                          // 血条
                          Positioned(
                            left: enemy.position.x - 30,
                            top: enemy.position.y + 35,
                            child: Container(
                              width: 60,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade800,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(color: Colors.white, width: 1),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: (currentHealth / maxHealth).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 敌人本体
                          Positioned(
                            left: enemy.position.x - 30,
                            top: enemy.position.y - 30,
                            child: _ShakeWidget(
                              shaking: isBeingAttacked,
                              child: MapEnemySprite(
                                enemy: enemy,
                                isBeingAttacked: isBeingAttacked,
                              ),
                            ),
                          ),
                        ];
                      },
                    ),
                    // Online players
                    ...mapService.onlinePlayers.map(
                      (onlinePlayer) {
                        return [
                          // Player name label
                          Positioned(
                            left: onlinePlayer.x - 40,
                            top: onlinePlayer.y - 70,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 1),
                              ),
                              child: Text(
                                '${onlinePlayer.playerName} Lv.${onlinePlayer.level}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          // Player character
                          Positioned(
                            left: onlinePlayer.x - 50,
                            top: onlinePlayer.y - 50,
                            child: StableCharacterAnimator(
                              state: onlinePlayer.isMoving
                                  ? CharacterAnimState.walk
                                  : CharacterAnimState.idle,
                              width: 100,
                              height: 100,
                            ),
                          ),
                        ];
                      },
                    ).expand((list) => list),
                    // 战利品
                    ...mapService.lootDrops.map(
                      (loot) {
                        IconData icon;
                        Color color;
                        String? iconPath;

                        switch (loot.type) {
                          case 'spirit_stone':
                            icon = Icons.monetization_on;
                            color = Colors.amber;
                            iconPath = GameIcons.getIconPath('Spirit Stone');
                            break;
                          case 'exp_pill':
                            icon = Icons.medication;
                            color = Colors.purple;
                            iconPath = GameIcons.getIconPath('Experience Pill');
                            break;
                          case 'equipment':
                            icon = loot.equipment!.icon ?? Icons.shield;
                            color = loot.equipment!.color;
                            iconPath = loot.equipment!.iconPath;
                            break;
                          default:
                            icon = Icons.star;
                            color = Colors.white;
                        }

                        // 如果正在被收集，显示飞向玩家的动画
                        if (loot.isBeingCollected) {
                          return LootCollectionEffect(
                            key: ValueKey(loot.id),
                            startPosition: Offset(loot.position.x, loot.position.y),
                            targetPosition: Offset(mapService.playerPosition.x, mapService.playerPosition.y),
                            icon: icon,
                            color: color,
                            iconPath: iconPath,
                            onComplete: () {
                              mapService.completeLootCollection(loot.id);
                            },
                          );
                        }

                        // 计算战利品到玩家的距离
                        final distance = loot.position.distanceTo(mapService.playerPosition);
                        final isNearby = distance < 10000; // 100 * 100

                        return Positioned(
                          left: loot.position.x - 20,
                          top: loot.position.y - 20,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 500),
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: 0.8 + (0.2 * value),
                                child: Opacity(
                                  opacity: value,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: iconPath != null ? Colors.transparent : color.withOpacity(0.8),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isNearby ? Colors.white : Colors.white.withOpacity(0.5),
                                        width: isNearby ? 3 : 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withOpacity(isNearby ? 0.8 : 0.5),
                                          blurRadius: isNearby ? 12 : 8,
                                          spreadRadius: isNearby ? 3 : 2,
                                        ),
                                      ],
                                    ),
                                    child: iconPath != null
                                        ? ClipOval(
                                            child: Image.asset(
                                              iconPath,
                                              width: 40,
                                              height: 40,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Icon(icon, color: Colors.white, size: 24);
                                              },
                                            ),
                                          )
                                        : Icon(icon, color: Colors.white, size: 24),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    // 击倒特效
                    ...mapService.deathEffects.map(
                      (effect) => Positioned(
                        left: 0,
                        top: 0,
                        child: DeathEffect(
                          position: Offset(effect.position.x, effect.position.y),
                          onComplete: () {},
                        ),
                      ),
                    ),
                    // 技能特效
                    ...mapService.skillEffects.map(
                      (effect) {
                        final skill = Skill.getSkillById(effect.skillId);
                        if (skill == null) return const SizedBox.shrink();

                        Widget effectWidget;
                        switch (skill.element) {
                          case 'thunder':
                            effectWidget = ThunderEffect(
                              position: Offset(effect.position.x, effect.position.y),
                              onComplete: () {},
                            );
                            break;
                          case 'spirit':
                            effectWidget = SpiritStrikeEffect(
                              start: Offset(effect.position.x, effect.position.y),
                              target: Offset(effect.target?.x ?? effect.position.x, effect.target?.y ?? effect.position.y),
                              onComplete: () {},
                            );
                            break;
                          case 'fire':
                            effectWidget = FlameBurstEffect(
                              position: Offset(effect.position.x, effect.position.y),
                              onComplete: () {},
                            );
                            break;
                          case 'heal':
                            effectWidget = MeditationEffect(
                              position: Offset(effect.position.x, effect.position.y),
                              onComplete: () {},
                            );
                            break;
                          case 'metal':
                            effectWidget = IronBodyEffect(
                              position: Offset(effect.position.x, effect.position.y),
                              onComplete: () {},
                            );
                            break;
                          default:
                            effectWidget = const SizedBox.shrink();
                        }

                        return Positioned(
                          left: 0,
                          top: 0,
                          child: effectWidget,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // 技能按钮（摇杆上方，贴着左边）
            if (_skillsExpanded)
              Positioned(
                bottom: 180,
                left: 16,
                child: Consumer2<MapService, GameProvider>(
                  builder: (context, mapService, gameProvider, _) {
                    if (mapService.playerDead) return const SizedBox.shrink();

                    final learnedSkills = gameProvider.player?.learnedSkills ?? [];

                    // 只显示已学习的技能
                    final availableSkills = Skill.allSkills
                        .where((skill) => learnedSkills.contains(skill.id))
                        .toList();

                    if (availableSkills.isEmpty) return const SizedBox.shrink();

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: availableSkills.map((skill) {
                        final remainingCD = mapService.getSkillRemainingCooldown(skill.id);
                        final isReady = remainingCD == 0;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              GestureDetector(
                                onTap: isReady ? () => mapService.useSkill(skill.id) : null,
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: isReady ? [
                                      BoxShadow(
                                        color: _getSkillColor(skill.element).withOpacity(0.5),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ] : null,
                                  ),
                                  child: ClipOval(
                                    child: _buildSkillImage(skill.name, isReady),
                                  ),
                                ),
                              ),
                              if (!isReady)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.black.withOpacity(0.6),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$remainingCD',
                                        style: const TextStyle(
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
                      }).toList(),
                    );
                  },
                ),
              ),
            // 死亡复活倒计时（轻量级提示）
            Consumer<MapService>(
              builder: (context, mapService, _) {
                if (!mapService.playerDead) return const SizedBox.shrink();

                final l10n = AppLocalizations.of(context)!;

                return Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.3), // 更浅的透明度
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.map_death_title,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${mapService.respawnCountdown}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              l10n.map_respawn_countdown,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getSkillColor(String element) {
    switch (element) {
      case 'thunder':
        return AppColors.spiritBlue;
      case 'spirit':
        return AppColors.rarityEpic;
      case 'fire':
        return AppColors.flameRed;
      case 'heal':
        return AppColors.jadeGreen;
      case 'metal':
        return AppColors.goldPrimary;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getSkillIcon(String element) {
    switch (element) {
      case 'thunder':
        return Icons.flash_on;
      case 'spirit':
        return Icons.auto_awesome;
      case 'fire':
        return Icons.local_fire_department;
      case 'heal':
        return Icons.healing;
      case 'metal':
        return Icons.shield;
      default:
        return Icons.star;
    }
  }

  Widget _buildSkillImage(String skillName, bool isReady) {
    final iconPath = GameIcons.getIconPath(skillName);

    if (iconPath != null) {
      return Image.asset(
        iconPath,
        fit: BoxFit.cover,
        color: isReady ? null : Colors.grey,
        colorBlendMode: isReady ? null : BlendMode.saturation,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.black26,
            child: Icon(
              Icons.star,
              color: Colors.white70,
              size: 24,
            ),
          );
        },
      );
    }

    return Container(
      color: Colors.black26,
      child: Icon(
        Icons.star,
        color: Colors.white70,
        size: 24,
      ),
    );
  }

  void _centerOnPlayer(MapService mapService) {
    setState(() {
      _manualCameraControl = false;
      final screenSize = MediaQuery.of(context).size;
      _cameraPosition = Offset(
        mapService.playerPosition.x - screenSize.width / 2,
        mapService.playerPosition.y - screenSize.height / 2,
      );
    });
  }

  Widget _buildControls(MapService mapService, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: AppSpacing.paddingMd,
              decoration: InkCardDecoration(
                backgroundColor: AppColors.inkMid,
                borderOpacity: 0.4,
                blurRadius: 15,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mapService.currentArea!.getLocalizedName(l10n),
                    style: AppTextStyles.h3,
                  ),
                  AppSpacing.gapXs,
                  Text(
                    l10n.map_enemies_count(mapService.enemies.length),
                    style: AppTextStyles.caption,
                  ),
                  if (mapService.enemies.isNotEmpty)
                    Text(
                      l10n.map_nearest_enemy(sqrt(mapService.enemies.map((e) => e.position.distanceTo(mapService.playerPosition)).reduce((a, b) => a < b ? a : b)).toInt()),
                      style: AppTextStyles.small,
                    ),
                  // Online players count
                  if (mapService.onlinePlayers.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: 16,
                          color: AppColors.spiritBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${mapService.onlinePlayers.length} online',
                          style: AppTextStyles.small.copyWith(
                            color: AppColors.spiritBlue,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.cyanElegant.withValues(alpha: 0.8),
                    AppColors.cyanElegant.withValues(alpha: 0.6),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyanElegant.withValues(alpha: 0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: FloatingActionButton(
                heroTag: 'center',
                onPressed: () => _centerOnPlayer(mapService),
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: const Icon(Icons.my_location, color: Colors.white),
              ),
            ),
          ),
          // 折叠/展开按钮
          Positioned(
            bottom: 40,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.inkMid.withValues(alpha: 0.9),
                    AppColors.inkDark.withValues(alpha: 0.9),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldPrimary.withValues(alpha: 0.2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: FloatingActionButton(
                heroTag: 'toggle_controls',
                mini: true,
                onPressed: () {
                  setState(() {
                    _skillsExpanded = !_skillsExpanded;
                  });
                },
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: Icon(
                  _skillsExpanded ? Icons.keyboard_arrow_left : Icons.keyboard_arrow_right,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          // 摇杆和技能（可折叠）
          if (_skillsExpanded) ...[
            Positioned(
              bottom: 40,
              left: 70,
              child: Joystick(
                onMove: (dx, dy) => mapService.movePlayer(dx, dy, manual: true),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShakeWidget extends StatefulWidget {
  final bool shaking;
  final Widget child;
  const _ShakeWidget({required this.shaking, required this.child});

  @override
  State<_ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<_ShakeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _animation = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void didUpdateWidget(covariant _ShakeWidget old) {
    super.didUpdateWidget(old);
    if (widget.shaking && !old.shaking) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.shaking) return widget.child;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final offset = _animation.value *
            (DateTime.now().millisecond % 2 == 0 ? 1 : -1);
        return Transform.translate(
          offset: Offset(offset, offset * 0.5),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
