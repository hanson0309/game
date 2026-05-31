import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/equipment_item.dart';
import '../models/material_item.dart';
import '../providers/game_provider.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../utils/game_icons.dart';
import '../utils/equipment_localizer.dart';
import '../utils/item_localizer.dart';
import '../utils/model_localizations.dart';

class InventoryDialog extends StatelessWidget {
  const InventoryDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const InventoryDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        return AlertDialog(
          backgroundColor: AppColors.primaryMid,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
          title: Text(
            AppLocalizations.of(context)!.inventory_title,
            style: AppTextStyles.h2,
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  TabBar(
                    indicatorColor: AppColors.goldPrimary,
                    labelColor: AppColors.goldPrimary,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
                    tabs: [
                      Tab(text: AppLocalizations.of(context)!.inventory_tab_equipment),
                      Tab(text: AppLocalizations.of(context)!.inventory_tab_items),
                      Tab(text: AppLocalizations.of(context)!.inventory_tab_materials),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _EquipmentTab(),
                        _ItemsTab(),
                        _MaterialsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            AppButton(
              onPressed: () => Navigator.of(context).pop(),
              type: AppButtonType.secondary,
              text: AppLocalizations.of(context)!.common_close,
              size: AppButtonSize.small,
            ),
          ],
        );
      },
    );
  }
}

class _EquipmentTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        if (gameProvider.globalInventory.isEmpty) {
          return Center(
            child: Container(
              padding: AppSpacing.paddingXl,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      gradient: RadialGradient(
                        colors: [
                          AppColors.flameRed.withValues(alpha: 0.2),
                          AppColors.flameRed.withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.flameRed.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      color: AppColors.flameRed,
                      size: 40,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.inventory_no_equipment,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.inventory_go_buy_equipment,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final Map<String, List<EquipmentItem>> groupedEquipment = {};
        for (final item in gameProvider.globalInventory) {
          final key = '${item.name}_${item.attackBonus}_${item.defenseBonus}_${item.healthBonus}_${item.manaBonus}';
          groupedEquipment.putIfAbsent(key, () => []).add(item);
        }

        return ListView(
          children: groupedEquipment.entries
              .map((entry) => _GroupedEquipmentItem(items: entry.value))
              .toList(),
        );
      },
    );
  }
}

class _GroupedEquipmentItem extends StatelessWidget {
  final List<EquipmentItem> items;

  const _GroupedEquipmentItem({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final item = items.first;
    final count = items.length;

    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final isEquipped = items.any((equipItem) =>
          gameProvider.equippedItems.any((equipped) =>
            equipped != null && equipped.id == equipItem.id));

        return Container(
          margin: EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            gradient: LinearGradient(
              colors: [
                AppColors.primaryMid.withValues(alpha: 0.8),
                AppColors.primaryDark.withValues(alpha: 0.9),
              ],
            ),
            border: Border.all(
              color: isEquipped ? AppColors.jadeGreen.withValues(alpha: 0.5) : AppColors.border,
              width: 1,
            ),
            boxShadow: isEquipped ? AppShadows.jadeGlow : AppShadows.small,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: AppRadius.card,
              onTap: () => _showEquipmentGroupDialog(context, items),
              child: Padding(
                padding: AppSpacing.paddingMd,
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            gradient: RadialGradient(
                              colors: [
                                item.qualityColor.withValues(alpha: 0.3),
                                item.qualityColor.withValues(alpha: 0.1),
                              ],
                            ),
                            border: Border.all(
                              color: item.qualityColor.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: item.iconPath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  child: Image.asset(
                                    item.iconPath!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        _getEquipmentIcon(item),
                                        color: _getEquipmentColor(item),
                                        size: 24,
                                      );
                                    },
                                  ),
                                )
                              : Icon(
                                  _getEquipmentIcon(item),
                                  color: _getEquipmentColor(item),
                                  size: 24,
                                ),
                        ),
                        if (count > 1)
                          Positioned(
                            top: 2,
                            right: 2,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.goldPrimary,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                border: Border.all(color: AppColors.goldLight, width: 1),
                              ),
                              child: Text(
                                'x$count',
                                style: AppTextStyles.small.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  EquipmentLocalizer.getDisplayName(AppLocalizations.of(context)!, item),
                                  style: AppTextStyles.body.copyWith(
                                    color: item.qualityColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isEquipped)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.jadeGreen,
                                    borderRadius: BorderRadius.circular(AppRadius.xs),
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!.inventory_equipped_label,
                                    style: AppTextStyles.small.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: 4,
                            children: [
                              if (item.attackBonus > 0) ...[
                                Icon(Icons.local_fire_department, color: AppColors.flameRed.withValues(alpha: 0.7), size: 14),
                                SizedBox(width: 2),
                                Text(
                                  '+${item.attackBonus}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.flameRed.withValues(alpha: 0.8)),
                                ),
                              ],
                              if (item.defenseBonus > 0) ...[
                                Icon(Icons.shield, color: AppColors.spiritBlue.withValues(alpha: 0.7), size: 14),
                                SizedBox(width: 2),
                                Text(
                                  '+${item.defenseBonus}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.spiritBlue.withValues(alpha: 0.8)),
                                ),
                              ],
                              if (item.healthBonus > 0) ...[
                                Icon(Icons.favorite, color: AppColors.jadeGreen.withValues(alpha: 0.7), size: 14),
                                SizedBox(width: 2),
                                Text(
                                  '+${item.healthBonus}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.jadeGreen.withValues(alpha: 0.8)),
                                ),
                              ],
                              if (item.manaBonus > 0) ...[
                                Icon(Icons.auto_awesome, color: AppColors.rarityEpic.withValues(alpha: 0.7), size: 14),
                                SizedBox(width: 2),
                                Text(
                                  '+${item.manaBonus}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.rarityEpic.withValues(alpha: 0.8)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEquipmentGroupDialog(BuildContext context, List<EquipmentItem> items) {
    if (items.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    final item = items.first;
    final localizedName = EquipmentLocalizer.getDisplayName(l10n, item);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          '$localizedName (x${items.length})',
          style: AppTextStyles.h3.copyWith(
            color: _getEquipmentColor(item),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.inventory_quantity(items.length),
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
            ),
            SizedBox(height: AppSpacing.sm),
            if (item.attackBonus > 0)
              Text(
                '${l10n.character_stats_attack}: +${item.attackBonus}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.flameRed),
              ),
            if (item.defenseBonus > 0)
              Text(
                '${l10n.character_stats_defense}: +${item.defenseBonus}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.spiritBlue),
              ),
            if (item.healthBonus > 0)
              Text(
                '${l10n.character_stats_health}: +${item.healthBonus}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.jadeGreen),
              ),
            if (item.manaBonus > 0)
              Text(
                '${l10n.character_stats_mana}: +${item.manaBonus}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.rarityEpic),
              ),
          ],
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: l10n.common_close,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }

  Color _getEquipmentColor(EquipmentItem item) {
    if (item.attackBonus > 20 || item.defenseBonus > 20 || item.healthBonus > 50 || item.manaBonus > 30) {
      return AppColors.rarityEpic;
    } else if (item.attackBonus > 10 || item.defenseBonus > 10 || item.healthBonus > 25 || item.manaBonus > 15) {
      return AppColors.rarityRare;
    } else if (item.attackBonus > 5 || item.defenseBonus > 5 || item.healthBonus > 10 || item.manaBonus > 5) {
      return AppColors.rarityUncommon;
    } else {
      return AppColors.rarityCommon;
    }
  }

  IconData _getEquipmentIcon(EquipmentItem item) {
    final name = item.name.toLowerCase();
    if (name.contains('sword') || name.contains('blade') || name.contains('weapon')) {
      return Icons.local_fire_department;
    } else if (name.contains('armor') || name.contains('shield')) {
      return Icons.shield;
    } else if (name.contains('staff')) {
      return Icons.auto_awesome;
    } else if (name.contains('ring')) {
      return Icons.circle;
    } else if (name.contains('necklace')) {
      return Icons.favorite;
    } else {
      return Icons.inventory;
    }
  }
}

class _ItemsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final itemInventory = gameProvider.itemInventory;

        if (itemInventory.isEmpty) {
          return Center(
            child: Container(
              padding: AppSpacing.paddingXl,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      gradient: RadialGradient(
                        colors: [
                          AppColors.textSecondary.withValues(alpha: 0.2),
                          AppColors.textSecondary.withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.textSecondary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.textSecondary,
                      size: 40,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.inventory_backpack_empty,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.inventory_go_buy_items,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          children: itemInventory.entries.map((entry) {
            final itemName = entry.key;
            final count = entry.value;
            return _InventoryItem(itemName: itemName, count: count);
          }).toList(),
        );
      },
    );
  }
}

class _InventoryItem extends StatelessWidget {
  final String itemName;
  final int count;

  const _InventoryItem({
    required this.itemName,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String description;
    IconData icon;
    Color color;
    String? iconPath;

    // 尝试从 GameIcons 获取图片路径
    iconPath = GameIcons.getIconPath(itemName);

    // 获取本地化的物品名称
    final localizedItemName = ItemLocalizer.getConsumableName(l10n, itemName);

    switch (itemName) {
      case '疗伤丹':
        description = l10n.item_effect_healing_pill(100);
        icon = Icons.healing;
        color = AppColors.flameRed;
        break;
      case '回灵丹':
        description = l10n.item_effect_mana_pill(80);
        icon = Icons.water_drop;
        color = AppColors.spiritBlue;
        break;
      case '经验丹':
        description = l10n.item_effect_exp_pill(50);
        icon = Icons.star;
        color = AppColors.goldPrimary;
        break;
      case '造气丹':
        description = l10n.item_effect_unknown;
        icon = Icons.auto_awesome;
        color = AppColors.rarityEpic;
        break;
      case '灵石':
        description = l10n.inventory_spirit_stone_currency_hint;
        icon = Icons.diamond;
        color = AppColors.goldLight;
        break;
      case '功法卷轴':
        description = l10n.inventory_technique_scroll_hint;
        icon = Icons.article;
        color = AppColors.rarityEpic;
        break;
      case '基础修炼手册':
        description = l10n.item_effect_unknown;
        icon = Icons.menu_book;
        color = AppColors.rarityEpic;
        break;
      default:
        description = l10n.item_effect_unknown;
        icon = Icons.help;
        color = AppColors.textSecondary;
    }

    return GestureDetector(
      onTap: () => _useItem(context, itemName),
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: AppRadius.card,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
              AppColors.primaryDark.withValues(alpha: 0.1),
            ],
          ),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.3),
                      color.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(
                    color: color.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: iconPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Image.asset(
                          iconPath,
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(icon, color: color, size: 28);
                          },
                        ),
                      )
                    : Icon(icon, color: color, size: 28),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedItemName,
                      style: AppTextStyles.body.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: color.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  'x$count',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _useItem(BuildContext context, String itemName) {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final localizedItemName = ItemLocalizer.getConsumableName(l10n, itemName);

    if (itemName == '灵石') {
      FloatingNotification.showWarning(
        context,
        l10n.inventory_spirit_stone_currency_hint,
      );
      return;
    }

    if (itemName == '功法卷轴' || itemName == '基础修炼手册') {
      FloatingNotification.showInfo(
        context,
        l10n.inventory_technique_scroll_hint,
      );
      return;
    }

    final craftingMaterials = ['灵草', '血莲', '蓝晶', '铁矿', '钢材', '魔晶'];
    if (craftingMaterials.contains(itemName)) {
      FloatingNotification.showWarning(
        context,
        l10n.inventory_crafting_material_hint(localizedItemName),
      );
      return;
    }

    final count = gameProvider.getItemCount(itemName);
    if (count <= 0) {
      FloatingNotification.showError(context, l10n.item_usage_insufficient(localizedItemName));
      return;
    }

    gameProvider.useItem(itemName);
    FloatingNotification.showSuccess(context, l10n.item_usage_success(1, localizedItemName));
  }

  void _showUseItemDialog(BuildContext context, String itemName, GameProvider gameProvider) {
    // This will be handled by the parent screen
    // For now, just show a simple notification
    final l10n = AppLocalizations.of(context)!;
    final localizedItemName = ItemLocalizer.getConsumableName(l10n, itemName);
    FloatingNotification.showInfo(
      context,
      l10n.item_usage_title(localizedItemName),
    );
  }
}

class _MaterialsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) {
          return Center(child: Text(l10n.inventory_loading, style: AppTextStyles.body));
        }

        final materials = player.materials;

        if (materials.isEmpty) {
          return Center(
            child: Container(
              padding: AppSpacing.paddingXl,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      gradient: RadialGradient(
                        colors: [
                          AppColors.goldPrimary.withValues(alpha: 0.2),
                          AppColors.goldPrimary.withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.goldPrimary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.goldPrimary,
                      size: 40,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.inventory_empty_title,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.inventory_empty_hint,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          children: materials.entries.map((entry) {
            return _MaterialItem(
              materialId: entry.key,
              count: entry.value,
            );
          }).toList(),
        );
      },
    );
  }
}

class _MaterialItem extends StatelessWidget {
  final String materialId;
  final int count;

  const _MaterialItem({
    required this.materialId,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialItem.getMaterialById(materialId);
    final materialName = material != null ? material.getLocalizedName(l10n) : materialId;
    final iconPath = material?.iconPath;

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.goldPrimary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: iconPath != null
            ? Image.asset(
                iconPath,
                width: 40,
                height: 40,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.inventory_2, color: AppColors.goldPrimary);
                },
              )
            : Icon(Icons.inventory_2, color: AppColors.goldPrimary),
        title: Text(
          materialName,
          style: AppTextStyles.body.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${l10n.inventory_recycle}: ${l10n.forge_spirit_stones(_getMaterialSellPrice(materialId))}',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldPrimary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: AppColors.goldPrimary.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Text(
                'x$count',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.goldPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: Icon(Icons.sell, color: AppColors.goldPrimary, size: 20),
              onPressed: () => _showSellDialog(context, materialId, count),
              tooltip: l10n.inventory_recycle,
            ),
          ],
        ),
      ),
    );
  }

  int _getMaterialSellPrice(String materialId) {
    final prices = {
      'beast_hide': 5, 'beast_bone': 8, 'beast_fang': 12,
      'beast_blood': 50, 'beast_core': 100,
      'magic_crystal': 60, 'demon_core': 120, 'shadow_essence': 200,
      'spirit_herbs': 15, 'pill_fragment': 40, 'technique_fragment': 150,
      'spirit_stone_fragment': 10, 'elemental_essence': 70, 'soul_crystal': 250,
    };
    return prices[materialId] ?? 1;
  }

  void _showSellDialog(BuildContext context, String materialId, int count) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    if (player == null) return;

    final material = MaterialItem.getMaterialById(materialId);
    final materialName = material?.name ?? materialId;
    final materialDesc = material?.description ?? '';
    final iconPath = material?.iconPath;
    final sellPrice = _getMaterialSellPrice(materialId);

    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: AppColors.goldPrimary.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        title: Row(
          children: [
            Icon(Icons.sell, color: AppColors.goldPrimary, size: 24),
            SizedBox(width: AppSpacing.sm),
            Text(l10n.inventory_recycle_title, style: AppTextStyles.h3.copyWith(color: AppColors.goldPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 材料图标和名称
            Container(
              padding: AppSpacing.paddingMd,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.goldPrimary.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  if (iconPath != null)
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Image.asset(
                        iconPath,
                        width: 60,
                        height: 60,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.inventory_2, color: AppColors.goldPrimary, size: 40);
                        },
                      ),
                    )
                  else
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(Icons.inventory_2, color: AppColors.goldPrimary, size: 40),
                    ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          materialName,
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (materialDesc.isNotEmpty) ...[
                          SizedBox(height: 4),
                          Text(
                            materialDesc,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.md),

            // 数量和价格信息
            Container(
              padding: AppSpacing.paddingMd,
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.inventory_owned_quantity,
                        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                      ),
                      Text(
                        '$count',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Divider(color: AppColors.border, height: 1),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(Icons.diamond, color: AppColors.goldPrimary, size: 16),
                      SizedBox(width: 4),
                      Text(
                        l10n.forge_spirit_stones(sellPrice),
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.goldPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (count > 1) ...[
                    SizedBox(height: AppSpacing.sm),
                    Divider(color: AppColors.border, height: 1),
                    SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.inventory_recycle_all,
                          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                        ),
                        Row(
                          children: [
                            Icon(Icons.diamond, color: AppColors.goldPrimary, size: 16),
                            SizedBox(width: 4),
                            Text(
                              '${sellPrice * count}',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.goldPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  onPressed: () => Navigator.pop(context),
                  text: l10n.common_cancel,
                  type: AppButtonType.secondary,
                  size: AppButtonSize.medium,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  onPressed: () {
                    player.consumeMaterials({materialId: 1});
                    player.spiritStones += sellPrice;
                    gameProvider.notifyListeners();
                    Navigator.pop(context);
                    FloatingNotification.showSuccess(context, l10n.inventory_recycle_success(sellPrice));
                  },
                  text: l10n.inventory_recycle,
                  type: AppButtonType.primary,
                  size: AppButtonSize.medium,
                ),
              ),
              if (count > 1) ...[
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    onPressed: () {
                      player.consumeMaterials({materialId: count});
                      player.spiritStones += sellPrice * count;
                      gameProvider.notifyListeners();
                      Navigator.pop(context);
                      FloatingNotification.showSuccess(context, l10n.inventory_recycle_success(sellPrice * count));
                    },
                    text: l10n.inventory_recycle_all,
                    type: AppButtonType.primary,
                    size: AppButtonSize.medium,
                  ),
                ),
              ],
            ],
          ),
        ],
      );
      },
    );
  }
}
