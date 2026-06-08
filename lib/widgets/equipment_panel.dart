import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/player.dart';
import '../models/equipment_item.dart';
import '../providers/game_provider.dart';
import '../widgets/floating_notification.dart';

// 装备槽位配置
class EquipmentSlotConfig {
  final int slotIndex;
  final EquipmentType type;
  final IconData placeholderIcon;
  final String labelKey; // Changed from label to labelKey

  const EquipmentSlotConfig({
    required this.slotIndex,
    required this.type,
    required this.placeholderIcon,
    required this.labelKey,
  });
}

// 8个装备槽位的配置
const List<EquipmentSlotConfig> equipmentSlots = [
  // 左侧 4 个槽位
  EquipmentSlotConfig(
    slotIndex: 0,
    type: EquipmentType.shoes,
    placeholderIcon: Icons.directions_run,
    labelKey: 'character_equipment_shoes',
  ),
  EquipmentSlotConfig(
    slotIndex: 1,
    type: EquipmentType.armor,
    placeholderIcon: Icons.shield,
    labelKey: 'character_equipment_armor',
  ),
  EquipmentSlotConfig(
    slotIndex: 2,
    type: EquipmentType.accessory,
    placeholderIcon: Icons.circle,
    labelKey: 'character_equipment_accessory1',
  ),
  EquipmentSlotConfig(
    slotIndex: 3,
    type: EquipmentType.accessory,
    placeholderIcon: Icons.circle,
    labelKey: 'character_equipment_accessory2',
  ),
  // 右侧 4 个槽位
  EquipmentSlotConfig(
    slotIndex: 4,
    type: EquipmentType.weapon,
    placeholderIcon: Icons.flash_on,
    labelKey: 'character_equipment_weapon',
  ),
  EquipmentSlotConfig(
    slotIndex: 5,
    type: EquipmentType.gloves,
    placeholderIcon: Icons.back_hand,
    labelKey: 'character_equipment_gloves',
  ),
  EquipmentSlotConfig(
    slotIndex: 6,
    type: EquipmentType.hat,
    placeholderIcon: Icons.auto_awesome,
    labelKey: 'character_equipment_hat',
  ),
  EquipmentSlotConfig(
    slotIndex: 7,
    type: EquipmentType.accessory,
    placeholderIcon: Icons.circle,
    labelKey: 'character_equipment_accessory3',
  ),
];

class EquipmentPanel extends StatelessWidget {
  final Player player;
  final Animation<double> floatingAnimation;

  const EquipmentPanel({
    super.key,
    required this.player,
    required this.floatingAnimation,
  });

  // Helper function to get localized label for a slot
  String _getSlotLabel(BuildContext context, String labelKey) {
    final l10n = AppLocalizations.of(context)!;
    switch (labelKey) {
      case 'character_equipment_weapon':
        return l10n.character_equipment_weapon;
      case 'character_equipment_armor':
        return l10n.character_equipment_armor;
      case 'character_equipment_shoes':
        return l10n.character_equipment_shoes;
      case 'character_equipment_gloves':
        return l10n.character_equipment_gloves;
      case 'character_equipment_hat':
        return l10n.character_equipment_hat;
      case 'character_equipment_accessory1':
        return l10n.character_equipment_accessory1;
      case 'character_equipment_accessory2':
        return l10n.character_equipment_accessory2;
      case 'character_equipment_accessory3':
        return l10n.character_equipment_accessory3;
      default:
        return labelKey;
    }
  }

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
            child: SizedBox(width: 80, child: _buildSideSlots(context, true)),
          ),
          // Right equipment slots
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(width: 80, child: _buildSideSlots(context, false)),
          ),
          // Auto-equip button
          Positioned(
            right: 0,
            bottom: 12,
            child: SizedBox(
              width: 96,
              height: 40,
              child: Consumer<GameProvider>(
                builder: (context, gameProvider, child) {
                  final l10n = AppLocalizations.of(context)!;
                  return ElevatedButton(
                    onPressed: () => _autoEquipAll(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.withValues(alpha: 0.8),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.character_auto_equip_button,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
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
      final slotConfig = equipmentSlots[slotIndex];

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
              constraints: const BoxConstraints(minHeight: 60, maxHeight: 80),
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
                  child: Stack(
                    children: [
                      // 背景装备图片影子
                      if (equippedItem == null)
                        Center(
                          child: Opacity(
                            opacity: 0.15,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                              child: Image.asset(
                                _getPlaceholderImage(slotConfig.type),
                                width: 40,
                                height: 40,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    slotConfig.placeholderIcon,
                                    color: Colors.white.withValues(alpha: 0.2),
                                    size: 32,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      // 装备图标
                      if (equippedItem != null)
                        Center(
                          child: equippedItem.iconPath != null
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
                                ),
                        ),
                    ],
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

  void _showEquippedItemDialog(
    BuildContext context,
    int slotIndex,
    EquipmentItem item,
  ) {
    final l10n = AppLocalizations.of(context)!;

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
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                final gameProvider = Provider.of<GameProvider>(
                  context,
                  listen: false,
                );
                gameProvider.unequipItem(slotIndex);
                FloatingNotification.showInfo(
                  context,
                  l10n.character_unequip_success,
                );
              },
              child: Text(
                l10n.character_dialog_unequip,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.common_cancel,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEquipmentSelection(BuildContext context, int slotIndex) {
    final slotConfig = equipmentSlots[slotIndex];
    final l10n = AppLocalizations.of(context)!;
    final slotLabel = _getSlotLabel(context, slotConfig.labelKey);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            // 过滤：只显示匹配槽位类型且未装备的装备
            final availableItems = gameProvider.globalInventory
                .where(
                  (item) =>
                      item.type == slotConfig.type &&
                      !gameProvider.equippedItems.any(
                        (equipped) => equipped?.id == item.id,
                      ),
                )
                .toList();

            // 调试信息
            debugPrint('📦 槽位: $slotLabel, 类型: ${slotConfig.type}');
            debugPrint('📦 背包总装备数: ${gameProvider.globalInventory.length}');
            debugPrint('📦 所有装备:');
            for (var item in gameProvider.globalInventory) {
              debugPrint('   - ${item.name} (类型: ${item.type})');
            }
            debugPrint('📦 可用装备数: ${availableItems.length}');

            return AlertDialog(
              backgroundColor: const Color(0xFF1a1a2e),
              title: Text(
                l10n.character_dialog_select_equipment(slotLabel),
                style: const TextStyle(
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
                      l10n.character_dialog_select_to_equip(slotLabel),
                      style: const TextStyle(color: Colors.cyan, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: availableItems.isEmpty
                          ? Center(
                              child: Text(
                                l10n.character_dialog_no_available(slotLabel),
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView(
                              children: availableItems
                                  .map(
                                    (item) => _buildSelectableEquipmentItem(
                                      context,
                                      item,
                                      slotIndex,
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.common_cancel,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSelectableEquipmentItem(
    BuildContext context,
    EquipmentItem item,
    int slotIndex,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: item.color.withValues(alpha: 0.3), width: 1),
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
            child: item.iconPath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      item.iconPath!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(item.icon, color: item.color, size: 20);
                      },
                    ),
                  )
                : Icon(item.icon, color: item.color, size: 20),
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
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
              final gameProvider = Provider.of<GameProvider>(
                context,
                listen: false,
              );
              gameProvider.equipItem(item, slotIndex);
              FloatingNotification.showSuccess(
                context,
                l10n.character_equip_success(item.name),
              );
            },
            icon: const Icon(Icons.add_circle, color: Colors.green),
          ),
        ],
      ),
    );
  }

  void _autoEquipAll(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    final l10n = AppLocalizations.of(context)!;

    if (player == null) return;

    int equippedCount = 0;
    int replacedCount = 0;
    List<String> messages = [];

    // 遍历每个装备槽位
    for (final slotConfig in equipmentSlots) {
      final slotIndex = slotConfig.slotIndex;
      final slotType = slotConfig.type;

      // 找到该类型的所有未装备的装备
      final availableItems = gameProvider.globalInventory
          .where(
            (item) =>
                item.type == slotType &&
                !gameProvider.equippedItems.any(
                  (equipped) => equipped?.id == item.id,
                ),
          )
          .toList();

      if (availableItems.isEmpty) continue;

      // 按总属性值排序，找到最好的装备
      availableItems.sort((a, b) => b.totalPower.compareTo(a.totalPower));
      final bestItem = availableItems.first;

      // 检查当前槽位是否有装备
      final currentEquipped = gameProvider.equippedItems[slotIndex];
      final slotLabel = _getSlotLabel(context, slotConfig.labelKey);

      if (currentEquipped == null) {
        // 槽位为空，直接装备
        gameProvider.equipItem(bestItem, slotIndex);
        equippedCount++;
        messages.add(
          l10n.character_synthesis_equip_slot(slotLabel, bestItem.name),
        );
      } else if (bestItem.totalPower > currentEquipped.totalPower) {
        // 背包里有更好的装备，替换
        gameProvider.equipItem(bestItem, slotIndex);
        replacedCount++;
        messages.add(
          l10n.character_synthesis_replace_slot(
            slotLabel,
            currentEquipped.name,
            bestItem.name,
          ),
        );
      }
    }

    if (equippedCount > 0 || replacedCount > 0) {
      String message = l10n.character_auto_equip_complete;
      if (equippedCount > 0)
        message +=
            '\n${l10n.character_auto_equip_equipped_count(equippedCount)}';
      if (replacedCount > 0)
        message +=
            '\n${l10n.character_auto_equip_replaced_count(replacedCount)}';

      FloatingNotification.showSuccess(context, message);

      // 打印详细信息到控制台
      debugPrint('📦 一键装备详情:');
      for (final msg in messages) {
        debugPrint('   $msg');
      }
    } else {
      FloatingNotification.showWarning(
        context,
        l10n.character_auto_equip_best_config,
      );
    }
  }

  // 查找空槽位
  int? _findEmptySlot(GameProvider gameProvider) {
    for (int slot = 0; slot < 8; slot++) {
      if (gameProvider.equippedItems[slot] == null) return slot;
    }
    return null;
  }

  // 获取装备类型对应的占位图片
  String _getPlaceholderImage(EquipmentType type) {
    switch (type) {
      case EquipmentType.weapon:
        return 'assets/equipment/weapons/Iron_sword.png';
      case EquipmentType.armor:
        return 'assets/equipment/armor/cloth_armor.png';
      case EquipmentType.shoes:
        return 'assets/equipment/armor/cloth_shoes.png';
      case EquipmentType.gloves:
        return 'assets/equipment/armor/cloth_gloves.png';
      case EquipmentType.hat:
        return 'assets/equipment/armor/shield.png';
      case EquipmentType.accessory:
        return 'assets/equipment/accessories/bronze_ring.png';
    }
  }
}
