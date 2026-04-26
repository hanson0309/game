import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/player.dart';
import '../models/equipment_item.dart';
import '../providers/game_provider.dart';
import '../widgets/floating_notification.dart';

class EquipmentPanel extends StatelessWidget {
  final Player player;
  final Animation<double> floatingAnimation;

  const EquipmentPanel({
    super.key,
    required this.player,
    required this.floatingAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Stack(
        children: [
          // Character image with floating effect
          Center(
            child: AnimatedBuilder(
              animation: floatingAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, floatingAnimation.value),
                  child: Image.asset(
                    'assets/images/characters/character_stand.png',
                    height: 500,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person,
                        size: 400,
                        color: Colors.cyan.withValues(alpha: 0.8),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // Left equipment slots
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 80,
              child: _buildSideSlots(context, true),
            ),
          ),
          // Right equipment slots
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 80,
              child: _buildSideSlots(context, false),
            ),
          ),
          // Auto-equip button
          Positioned(
            right: 7,
            bottom: 20,
            child: SizedBox(
              width: 65,
              height: 30,
              child: Consumer<GameProvider>(
                builder: (context, gameProvider, child) {
                  return ElevatedButton(
                    onPressed: () => _autoEquipAll(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.withValues(alpha: 0.8),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: const Text(
                      '一键装备',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideSlots(BuildContext context, bool isLeft) {
    List<Widget> children = List.generate(4, (index) {
      final slotIndex = isLeft ? index : index + 4;
      return Flexible(
        child: Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            final equippedItem = gameProvider.equippedItems[slotIndex];
            final rarityColor = equippedItem != null
                ? equippedItem.color
                : Colors.white.withValues(alpha: 0.3);

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 70,
              constraints: const BoxConstraints(
                minHeight: 60,
                maxHeight: 80,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: rarityColor.withValues(alpha: 0.6),
                  width: 2,
                ),
                gradient: equippedItem != null
                    ? LinearGradient(
                        colors: [
                          rarityColor.withValues(alpha: 0.2),
                          rarityColor.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: equippedItem == null
                    ? Colors.black.withValues(alpha: 0.3)
                    : null,
                boxShadow: equippedItem != null
                    ? [
                        BoxShadow(
                          color: rarityColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _handleSlotTap(context, slotIndex),
                  child: Center(
                    child: equippedItem != null
                        ? (equippedItem.iconPath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  equippedItem.iconPath!,
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      equippedItem.icon ?? Icons.shield,
                                      color: equippedItem.color,
                                      size: 24,
                                    );
                                  },
                                ),
                              )
                            : Icon(
                                equippedItem.icon ?? Icons.shield,
                                color: equippedItem.color,
                                size: 24,
                              ))
                        : Icon(
                            Icons.add,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: 20,
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  void _handleSlotTap(BuildContext context, int slotIndex) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final equippedItem = gameProvider.equippedItems[slotIndex];

    if (equippedItem != null) {
      _showEquippedItemDialog(context, slotIndex, equippedItem);
    } else {
      _showEquipmentSelection(context, slotIndex);
    }
  }

  void _showEquippedItemDialog(BuildContext context, int slotIndex, EquipmentItem item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1a1a2e),
          title: Text(
            item.name,
            style: TextStyle(
              color: item.color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item.iconPath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        item.iconPath!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            item.icon ?? Icons.shield,
                            color: item.color,
                            size: 48,
                          );
                        },
                      ),
                    )
                  : Icon(
                      item.icon ?? Icons.shield,
                      color: item.color,
                      size: 48,
                    ),
              const SizedBox(height: 16),
              Text(
                item.description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                final gameProvider = Provider.of<GameProvider>(context, listen: false);
                gameProvider.unequipItem(slotIndex);
                FloatingNotification.showInfo(
                  context,
                  '📦 装备已卸载',
                );
              },
              child: const Text(
                '卸载',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '取消',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEquipmentSelection(BuildContext context, int slotIndex) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1a1a2e),
              title: const Text(
                '选择装备',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: Column(
                  children: [
                    Text(
                      '选择要装备的物品 - 槽位 ${slotIndex + 1}',
                      style: const TextStyle(
                        color: Colors.cyan,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView(
                        children: gameProvider.globalInventory
                            .where((item) => !gameProvider.equippedItems.contains(item))
                            .map((item) => _buildSelectableEquipmentItem(context, item, slotIndex))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    '取消',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSelectableEquipmentItem(BuildContext context, EquipmentItem item, int slotIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(
          color: item.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: item.color.withValues(alpha: 0.2),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: item.color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
              final gameProvider = Provider.of<GameProvider>(context, listen: false);
              gameProvider.equipItem(item, slotIndex);
              FloatingNotification.showSuccess(
                context,
                '✨ 已装备: ${item.name}',
              );
            },
            icon: const Icon(
              Icons.add_circle,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  void _autoEquipAll(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;

    if (player == null) return;

    int equippedCount = 0;
    List<String> equippedItems = [];

    for (final item in List.from(gameProvider.globalInventory)) {
      bool alreadyEquipped = gameProvider.equippedItems.any((equipped) =>
        equipped != null && equipped.id == item.id && equipped.name == item.name);

      if (alreadyEquipped) continue;

      int? targetSlot = _findBestSlotForItem(item, gameProvider);

      if (targetSlot != null) {
        gameProvider.equipItem(item, targetSlot);
        equippedCount++;
        equippedItems.add(item.name);

        if (equippedCount >= 8) break;
      }
    }

    if (equippedCount > 0) {
      FloatingNotification.showSuccess(
        context,
        '✨ 一键装备完成！装备了 $equippedCount 件装备',
      );
    } else {
      FloatingNotification.showWarning(
        context,
        '💡 没有找到可装备的装备',
      );
    }
  }

  int? _findBestSlotForItem(EquipmentItem item, GameProvider gameProvider) {
    if (item.name.contains('剑') || item.name.contains('刀') || item.name.contains('枪') || item.attackBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }

    if (item.name.contains('甲') || item.name.contains('盾') || item.name.contains('护') || item.defenseBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }

    if (item.name.contains('法') || item.name.contains('帽') || item.name.contains('冠') || item.manaBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }

    if (item.name.contains('项链') || item.name.contains('戒指') || item.name.contains('护符') || item.healthBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }

    for (int slot = 0; slot < 8; slot++) {
      if (gameProvider.equippedItems[slot] == null) return slot;
    }

    return null;
  }
}
