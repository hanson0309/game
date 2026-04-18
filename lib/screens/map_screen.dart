import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/map_service.dart';
import '../providers/game_provider.dart';
import '../widgets/joystick.dart';
import '../widgets/fireball_effect.dart';
import '../widgets/dark_energy_effect.dart';
import '../widgets/death_effect.dart';
import '../widgets/skill_effects.dart';
import '../widgets/loot_collection_effect.dart';
import '../models/skill.dart';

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameProvider = context.read<GameProvider>();
      final mapService = context.read<MapService>();

      mapService.setPlayer(gameProvider.player!);

      // 设置战利品拾取回调
      mapService.onItemPickup = (itemName, amount) {
        gameProvider.addItemToInventory(itemName, amount);
      };
      mapService.onEquipmentPickup = (equipment) {
        gameProvider.addEquipmentToInventory(equipment);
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
                    // 玩家范围圆圈
                    Positioned(
                      left: mapService.playerPosition.x - 50,
                      top: mapService.playerPosition.y - 50,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.cyan.withOpacity(0.4), width: 2),
                        ),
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
                      left: mapService.playerPosition.x - 35,
                      top: mapService.playerPosition.y - 35,
                      child: _ShakeWidget(
                        shaking: mapService.playerShaking,
                        child: Image.asset(
                          'assets/images/characters/map_character/character1.png',
                          width: 70,
                          height: 70,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Icon(Icons.person, color: Colors.white, size: 30),
                            );
                          },
                        ),
                      ),
                    ),
                    ...mapService.enemies.expand(
                      (enemy) {
                        final currentHealth = enemy.currentHealth;
                        final maxHealth = enemy.maxHealth;
                        final isBeingAttacked = mapService.inCombatWithEnemyId == enemy.id;

                        return [
                          // 敌人范围圆圈
                          Positioned(
                            left: enemy.position.x - 45,
                            top: enemy.position.y - 45,
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isBeingAttacked
                                      ? Colors.red.withOpacity(0.6)
                                      : Colors.red.withOpacity(0.25),
                                  width: isBeingAttacked ? 2 : 1,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: enemy.position.x - 30,
                            top: enemy.position.y + 45,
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
                              child: Image.asset(
                                'assets/images/enemies/敌人1.png',
                                width: 60,
                                height: 60,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade700,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.red.shade900, width: 2),
                                    ),
                                    child: const Icon(Icons.bug_report, color: Colors.white, size: 24),
                                  );
                                },
                              ),
                            ),
                          ),
                        ];
                      },
                    ),
                    // 火球特效
                    ...mapService.attackEffects.map(
                      (effect) => Positioned(
                        left: 0,
                        top: 0,
                        child: effect.isPlayerAttack
                            ? FireballEffect(
                                start: Offset(effect.start.x, effect.start.y),
                                target: Offset(effect.target.x, effect.target.y),
                                onComplete: () {},
                              )
                            : DarkEnergyEffect(
                                start: Offset(effect.start.x, effect.start.y),
                                target: Offset(effect.target.x, effect.target.y),
                                onComplete: () {},
                              ),
                      ),
                    ),
                    // 战利品
                    ...mapService.lootDrops.map(
                      (loot) {
                        IconData icon;
                        Color color;
                        switch (loot.type) {
                          case 'spirit_stone':
                            icon = Icons.monetization_on;
                            color = Colors.amber;
                            break;
                          case 'exp_pill':
                            icon = Icons.medication;
                            color = Colors.purple;
                            break;
                          case 'equipment':
                            icon = loot.equipment!.icon;
                            color = loot.equipment!.color;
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
                                      color: color.withOpacity(0.8),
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
                                    child: Icon(icon, color: Colors.white, size: 24),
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
                              FloatingActionButton(
                                heroTag: skill.id,
                                mini: true,
                                onPressed: isReady ? () => mapService.useSkill(skill.id) : null,
                                backgroundColor: isReady ? _getSkillColor(skill.element) : Colors.grey,
                                child: Icon(_getSkillIcon(skill.element), size: 20),
                              ),
                              if (!isReady)
                                Positioned.fill(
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
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            // 死亡复活倒计时（全屏覆盖）
            Consumer<MapService>(
              builder: (context, mapService, _) {
                if (!mapService.playerDead) return const SizedBox.shrink();

                return Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.85),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(48),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.red, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.dangerous, color: Colors.red, size: 80),
                            const SizedBox(height: 24),
                            const Text(
                              '你已死亡',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              '${mapService.respawnCountdown}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 72,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              '秒后复活',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 24,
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
        return Colors.cyan;
      case 'spirit':
        return Colors.purple;
      case 'fire':
        return Colors.deepOrange;
      case 'heal':
        return Colors.green;
      case 'metal':
        return Colors.amber;
      default:
        return Colors.grey;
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
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            child: Card(
              color: Colors.black.withOpacity(0.7),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mapService.currentArea!.name,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '敌人: ${mapService.enemies.length}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    if (mapService.enemies.isNotEmpty)
                      Text(
                        '最近敌人距离: ${sqrt(mapService.enemies.map((e) => e.position.distanceTo(mapService.playerPosition)).reduce((a, b) => a < b ? a : b)).toInt()}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'center',
              onPressed: () => _centerOnPlayer(mapService),
              backgroundColor: Colors.blue,
              child: const Icon(Icons.my_location),
            ),
          ),
          // 折叠/展开按钮
          Positioned(
            bottom: 40,
            left: 16,
            child: FloatingActionButton(
              heroTag: 'toggle_controls',
              mini: true,
              onPressed: () {
                setState(() {
                  _skillsExpanded = !_skillsExpanded;
                });
              },
              backgroundColor: Colors.black.withOpacity(0.7),
              child: Icon(_skillsExpanded ? Icons.keyboard_arrow_left : Icons.keyboard_arrow_right),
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
