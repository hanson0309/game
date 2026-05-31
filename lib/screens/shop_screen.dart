import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop.dart';
import '../models/player.dart';
import '../models/cultivation_realm.dart';
import '../services/shop_service.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/rarity_badge.dart';
import '../widgets/common/stat_row.dart';
import '../l10n/app_localizations.dart';
import '../utils/item_localizer.dart';
import 'forge_screen_simple.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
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
      backgroundColor: AppColors.inkDark,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          l10n.shop_title,
          style: AppTextStyles.h2,
        ),
        backgroundColor: AppColors.inkMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.construction, color: AppColors.goldPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ForgeScreenSimple()),
              );
            },
            tooltip: l10n.shop_forge_tooltip,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          indicatorWeight: 3,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          isScrollable: true,
          tabs: [
            Tab(text: l10n.shop_tab_general),
            Tab(text: l10n.shop_tab_weapons),
            Tab(text: l10n.shop_tab_techniques),
            Tab(text: l10n.shop_tab_pills),
            Tab(text: l10n.shop_tab_treasures),
          ],
        ),
      ),
      body: Consumer2<ShopService, GameProvider>(
        builder: (context, shopService, gameProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildShopView(shopService, gameProvider, 'general_shop'),
              _buildShopView(shopService, gameProvider, 'weapon_shop'),
              _buildShopView(shopService, gameProvider, 'technique_pavilion'),
              _buildShopView(shopService, gameProvider, 'alchemy_shop'),
              _buildShopView(shopService, gameProvider, 'rare_goods'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShopView(ShopService shopService, GameProvider gameProvider, String shopId) {
    final l10n = AppLocalizations.of(context)!;
    final shop = shopService.getShop(shopId);
    final player = gameProvider.player;

    if (shop == null || player == null) {
      return _buildEmptyState(l10n.shop_closed);
    }

    // 检查商店是否解锁
    if (player.level < shop.playerLevelRequired) {
      return _buildLockedShop(shop);
    }

    final items = shopService.getShopItems(shopId, player);

    if (items.isEmpty) {
      return _buildEmptyState(l10n.shop_empty);
    }

    return Column(
      children: [
        // 商店信息栏
        _buildShopHeader(shop, player),
        
        // 商品列表
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildItemCard(item, shopService, gameProvider);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShopHeader(Shop shop, Player player) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.8),
            AppColors.primaryMid.withValues(alpha: 0.4),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: AppSpacing.paddingSm,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.goldPrimary.withValues(alpha: 0.3),
                      AppColors.goldPrimary.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Icon(
                  _getShopIcon(shop.type),
                  color: AppColors.goldPrimary,
                  size: 24,
                ),
              ),
              AppSpacing.hGapSm,
              Text(
                shop.name,
                style: AppTextStyles.h3,
              ),
              const Spacer(),
              _buildCurrencyDisplay(player),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            shop.description,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyDisplay(Player player) {
    return Container(
      padding: AppSpacing.paddingSm,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.goldPrimary.withValues(alpha: 0.2),
            AppColors.goldPrimary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
        boxShadow: AppShadows.goldGlow,
      ),
      child: Row(
        children: [
          Icon(Icons.diamond, color: AppColors.goldPrimary, size: 16),
          AppSpacing.hGapXs,
          Text(
            '${player.spiritStones}',
            style: AppTextStyles.numberMedium.copyWith(color: AppColors.goldPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(ShopItem item, ShopService shopService, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final player = gameProvider.player!;
    final price = item.cheapestPrice;
    final canAfford = price != null && _canPlayerAfford(player, price);
    final rarityColor = _getRarityColor(item.rarity);

    // 获取本地化的名称和描述
    String localizedName = item.name;
    String localizedDescription = item.description;

    if (item.type == ShopItemType.equipment) {
      localizedName = ItemLocalizer.getEquipmentName(l10n, item.id);
      final desc = ItemLocalizer.getEquipmentDescription(l10n, item.id);
      if (desc.isNotEmpty) {
        localizedDescription = desc;
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      child: RarityCard(
        rarity: _getRarityText(item.rarity),
        showGlow: true,
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 商品标题和图标
              Row(
                children: [
                  // 商品图标 - 如果有图片就直接显示，否则显示带背景的类型图标
                  item.iconPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Image.asset(
                            item.iconPath!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              // 图片加载失败时显示带背景的类型图标
                              return Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      rarityColor.withValues(alpha: 0.6),
                                      rarityColor.withValues(alpha: 0.2),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getRarityColor(item.rarity).withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: _buildItemTypeIcon(item.type),
                              );
                            },
                          ),
                        )
                      : Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                rarityColor.withValues(alpha: 0.6),
                                rarityColor.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            boxShadow: [
                              BoxShadow(
                                color: _getRarityColor(item.rarity).withValues(alpha: 0.3),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: _buildItemTypeIcon(item.type),
                        ),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizedName,
                          style: AppTextStyles.getRarityStyle(_getRarityText(item.rarity)),
                        ),
                        AppSpacing.gapXs,
                        Text(
                          localizedDescription,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  RarityBadge(
                    rarity: _getRarityText(item.rarity),
                    size: RarityBadgeSize.medium,
                  ),
                ],
              ),

              AppSpacing.gapMd,

              // 商品属性
              if (item.itemData != null)
                _buildItemStats(item.itemData!),

              AppSpacing.gapMd,

              // 价格和购买按钮
              Row(
                children: [
                    if (price != null) ...[
                    Container(
                      padding: AppSpacing.paddingSm,
                      decoration: BoxDecoration(
                        color: AppColors.primaryMid.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: _getCurrencyColor(price.currency).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _getCurrencyIcon(price.currency),
                            color: _getCurrencyColor(price.currency),
                            size: 20,
                          ),
                          AppSpacing.hGapXs,
                            Text(
                              price.displayText,
                              style: AppTextStyles.numberMedium.copyWith(
                                color: canAfford ? AppColors.textPrimary : AppColors.danger,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  AppButton(
                    text: canAfford ? l10n.shop_item_buy : l10n.shop_item_cannot_afford,
                    type: canAfford ? AppButtonType.primary : AppButtonType.secondary,
                    size: AppButtonSize.small,
                    onPressed: canAfford
                        ? () {
                            if (item.type == ShopItemType.consumable) {
                              _showBatchPurchaseDialog(item, shopService, gameProvider);
                            } else {
                              _purchaseItem(item, shopService, gameProvider);
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemTypeIcon(ShopItemType type) {
    IconData icon;
    Color color;

    switch (type) {
      case ShopItemType.equipment:
        icon = Icons.shield;
        color = AppColors.rarityEpic;
        break;
      case ShopItemType.technique:
        icon = Icons.book;
        color = AppColors.rarityLegendary;
        break;
      case ShopItemType.consumable:
        icon = Icons.local_pharmacy;
        color = AppColors.jadeGreen;
        break;
      case ShopItemType.material:
        icon = Icons.build;
        color = AppColors.textSecondary;
        break;
      case ShopItemType.special:
        icon = Icons.star;
        color = AppColors.goldPrimary;
        break;
    }

    return Icon(icon, color: color, size: 24);
  }


  Widget _buildItemStats(Map<String, dynamic> itemData) {
    final l10n = AppLocalizations.of(context)!;
    final stats = <Widget>[];

    itemData.forEach((key, value) {
      String displayKey = key;
      String displayValue = value.toString();
      IconData? icon;
      Color? iconColor;

      switch (key) {
        case 'attack':
          displayKey = l10n.equipment_stat_attack;
          icon = Icons.flash_on;
          iconColor = AppColors.flameRed;
          break;
        case 'defense':
          displayKey = l10n.equipment_stat_defense;
          icon = Icons.shield;
          iconColor = AppColors.spiritBlue;
          break;
        case 'durability':
          displayKey = l10n.equipment_stat_durability;
          icon = Icons.favorite;
          iconColor = AppColors.jadeGreen;
          break;
        case 'healAmount':
          displayKey = l10n.equipment_stat_heal_amount;
          icon = Icons.healing;
          iconColor = AppColors.jadeGreen;
          break;
        case 'manaAmount':
          displayKey = l10n.equipment_stat_mana_amount;
          icon = Icons.water_drop;
          iconColor = AppColors.spiritBlue;
          break;
        case 'expAmount':
          displayKey = l10n.equipment_stat_exp_amount;
          icon = Icons.star;
          iconColor = AppColors.goldPrimary;
          break;
        case 'expBonus':
          displayKey = l10n.equipment_stat_exp_bonus;
          displayValue = '${(double.parse(value.toString()) * 100).round()}%';
          icon = Icons.trending_up;
          iconColor = AppColors.goldPrimary;
          break;
        case 'attackBonus':
          displayKey = l10n.equipment_stat_attack_bonus;
          displayValue = '${(double.parse(value.toString()) * 100).round()}%';
          icon = Icons.add_circle;
          iconColor = AppColors.flameRed;
          break;
      }

      if (displayKey != key && icon != null) {
        stats.add(
          StatRow(
            label: displayKey,
            value: displayValue,
            icon: icon,
            iconColor: iconColor!,
          ),
        );
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: stats,
    );
  }

  Widget _buildLockedShop(Shop shop) {
    final l10n = AppLocalizations.of(context)!;
    final realmColor = AppColors.getRealmColor(shop.playerLevelRequired);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: AppSpacing.paddingXl,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock,
              size: 64,
              color: AppColors.textSecondary,
            ),
          ),
          AppSpacing.gapMd,
          Text(
            l10n.shop_locked(shop.name),
            style: AppTextStyles.h3,
          ),
          AppSpacing.gapSm,
          Container(
            padding: AppSpacing.paddingSm,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  realmColor.withValues(alpha: 0.2),
                  realmColor.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: realmColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              l10n.shop_unlock_requirement(_getLevelName(shop.playerLevelRequired)),
              style: AppTextStyles.body.copyWith(color: realmColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store,
            size: 64,
            color: AppColors.textSecondary,
          ),
          AppSpacing.gapMd,
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  // 辅助方法
  IconData _getShopIcon(ShopType type) {
    switch (type) {
      case ShopType.general:
        return Icons.store;
      case ShopType.equipment:
        return Icons.shield;
      case ShopType.technique:
        return Icons.book;
      case ShopType.consumable:
        return Icons.local_pharmacy;
      case ShopType.limited:
        return Icons.star;
      case ShopType.contribution:
        return Icons.emoji_events;
    }
  }

  IconData _getCurrencyIcon(CurrencyType currency) {
    switch (currency) {
      case CurrencyType.spiritStones:
        return Icons.diamond;
      case CurrencyType.jadePearls:
        return Icons.circle;
      case CurrencyType.contribution:
        return Icons.star;
    }
  }

  Color _getCurrencyColor(CurrencyType currency) {
    switch (currency) {
      case CurrencyType.spiritStones:
        return AppColors.goldPrimary;
      case CurrencyType.jadePearls:
        return AppColors.jadeGreen;
      case CurrencyType.contribution:
        return AppColors.rarityEpic;
    }
  }

  Color _getRarityColor(ItemRarity rarity) {
    switch (rarity) {
      case ItemRarity.common:
        return AppColors.rarityCommon;
      case ItemRarity.uncommon:
        return AppColors.rarityUncommon;
      case ItemRarity.rare:
        return AppColors.rarityRare;
      case ItemRarity.epic:
        return AppColors.rarityEpic;
      case ItemRarity.legendary:
        return AppColors.rarityLegendary;
      case ItemRarity.mythic:
        return AppColors.rarityMythic;
    }
  }

  String _getRarityText(ItemRarity rarity) {
    final l10n = AppLocalizations.of(context)!;
    switch (rarity) {
      case ItemRarity.common:
        return l10n.equipment_rarity_common;
      case ItemRarity.uncommon:
        return l10n.equipment_rarity_uncommon;
      case ItemRarity.rare:
        return l10n.equipment_rarity_rare;
      case ItemRarity.epic:
        return l10n.equipment_rarity_epic;
      case ItemRarity.legendary:
        return l10n.equipment_rarity_legendary;
      case ItemRarity.mythic:
        return l10n.equipment_rarity_mythic;
    }
  }

  String _getLevelName(int level) {
    final realm = CultivationRealm.getRealmByLevel(level);
    return realm.name;
  }

  bool _canPlayerAfford(Player player, ItemPrice price) {
    switch (price.currency) {
      case CurrencyType.spiritStones:
        return player.spiritStones >= price.actualPrice;
      case CurrencyType.jadePearls:
      case CurrencyType.contribution:
        return false; // 暂未实现其他货币
    }
  }

  // 将商店ID映射为合理的装备ID
  int _getEquipmentIdFromShopId(String shopId) {
    // 创建一个固定的ID映射，避免使用hashCode
    final idMap = {
      'wooden_sword': 1,
      'iron_sword': 2,
      'steel_armor': 3,
      'bronze_ring': 4,
      'jade_necklace': 5,
      'cloth_boots': 6,
      'leather_belt': 7,
      'cloth_gloves': 8,
      'cloth_hat': 9,
      'power_rune': 10,
      'ruby_gem': 11,
    };
    
    return idMap[shopId] ?? 1; // 默认返回1，避免0或负数
  }

  void _purchaseItem(ShopItem item, ShopService shopService, GameProvider gameProvider) {
    AudioService().playClickSound();
    
    final result = shopService.purchaseItem(item.id, gameProvider.player!);
    
    if (result.success) {
      // 如果是装备类物品，添加到全局背包
      if (item.type == ShopItemType.equipment) {
        // 使用合理的ID映射，避免hashCode产生的巨大数值
        final equipmentId = _getEquipmentIdFromShopId(item.id);
        // 传递商店中的实际属性数据
        gameProvider.purchaseEquipmentFromShop(item.name, item.description, equipmentId, item.itemData);
        debugPrint('🛒 购买装备: ${item.name}, ID: $equipmentId');
      } else if (item.type == ShopItemType.technique) {
        // 功法类物品，直接学习（跳过修炼点检查，因为已经花费灵石购买）
        final techniqueId = item.itemData?['techniqueId'] as String?;
        if (techniqueId != null) {
          final success = gameProvider.learnTechnique(techniqueId, skipCostCheck: true);
          if (success) {
            debugPrint('📚 学习功法: ${item.name} (ID: $techniqueId)');
            _showTechniqueLearnedDialog(item);
          } else {
            final l10n = AppLocalizations.of(context)!;
            _showPurchaseFailDialog(l10n.shop_technique_learn_fail);
          }
          return;
        } else {
          debugPrint('⚠️ 功法商品缺少techniqueId: ${item.name}');
          final l10n = AppLocalizations.of(context)!;
          _showPurchaseFailDialog(l10n.shop_technique_data_error);
          return;
        }
      } else {
        // 其他类型的物品（道具）添加到道具背包
        final quantity = result.itemData?['quantity'] ?? 1;
        gameProvider.purchaseItemFromShop(item.name, quantity);
        debugPrint('🛒 购买道具: ${item.name} x$quantity');
      }
      _showPurchaseSuccessDialog(item, result);
    } else {
      _showPurchaseFailDialog(result.message);
    }
  }

  void _showPurchaseSuccessDialog(ShopItem item, PurchaseResult result) {
    final l10n = AppLocalizations.of(context)!;
    FloatingNotification.showSuccess(
      context,
      l10n.shop_purchase_success(item.name),
    );
  }

  void _showPurchaseFailDialog(String message) {
    FloatingNotification.showError(
      context,
      '❌ $message',
    );
  }

  void _showTechniqueLearnedDialog(ShopItem item) {
    final l10n = AppLocalizations.of(context)!;
    FloatingNotification.showSuccess(
      context,
      l10n.shop_learn_success(item.name),
    );
  }

  // 显示批量购买对话框
  void _showBatchPurchaseDialog(ShopItem item, ShopService shopService, GameProvider gameProvider) {
    final price = item.cheapestPrice;
    if (price == null) return;
    final l10n = AppLocalizations.of(context)!;

    int selectedCount = 1;
    final maxAffordable = (gameProvider.player!.spiritStones / price.actualPrice).floor();
    final maxCount = maxAffordable > 10 ? 10 : maxAffordable; // 限制最多一次购买10个

    if (maxCount <= 0) {
      _showPurchaseFailDialog(l10n.shop_insufficient_spirit_stones);
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final totalCost = price.actualPrice * selectedCount;
            final canAfford = gameProvider.player!.spiritStones >= totalCost;
            
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 320,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryMid.withValues(alpha: 0.95),
                      AppColors.primaryDark.withValues(alpha: 0.95),
                    ],
                  ),
                  borderRadius: AppRadius.dialog,
                  border: Border.all(
                    color: AppColors.goldPrimary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: AppShadows.goldGlow,
                ),
                child: Padding(
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 标题区域
                      Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.goldPrimary.withValues(alpha: 0.2),
                              AppColors.goldPrimary.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildItemTypeIcon(item.type),
                            AppSpacing.hGapSm,
                            Text(
                              l10n.shop_purchase_dialog_title(item.name),
                              style: AppTextStyles.h3,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,

                      // 当前灵石显示
                      Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          color: AppColors.primaryMid.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.diamond, color: AppColors.goldPrimary, size: 20),
                            AppSpacing.hGapSm,
                            Text(
                              l10n.shop_current_spirit_stones(gameProvider.player!.spiritStones),
                              style: AppTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,

                      // 购买数量选择
                      Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.goldPrimary.withValues(alpha: 0.1),
                              AppColors.goldPrimary.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              l10n.shop_purchase_quantity(selectedCount),
                              style: AppTextStyles.h3,
                            ),
                            AppSpacing.gapSm,
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: AppColors.goldPrimary,
                                inactiveTrackColor: AppColors.textSecondary.withValues(alpha: 0.3),
                                thumbColor: AppColors.goldPrimary,
                                overlayColor: AppColors.goldPrimary.withValues(alpha: 0.2),
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                                trackHeight: 6,
                              ),
                              child: Slider(
                                value: selectedCount.toDouble(),
                                min: 1,
                                max: maxCount.toDouble(),
                                divisions: maxCount > 1 ? maxCount - 1 : null,
                                onChanged: (double value) {
                                  setState(() {
                                    selectedCount = value.round();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,

                      // 费用预览
                      Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.goldPrimary.withValues(alpha: 0.2),
                              AppColors.goldPrimary.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
                          boxShadow: AppShadows.goldGlow,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.diamond,
                              color: AppColors.goldPrimary,
                              size: 20,
                            ),
                            AppSpacing.hGapSm,
                            Text(
                              l10n.shop_total_cost(totalCost),
                              style: AppTextStyles.numberMedium.copyWith(
                                color: canAfford ? AppColors.goldPrimary : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapLg,

                      // 按钮区域
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: l10n.button_cancel,
                              type: AppButtonType.secondary,
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                          AppSpacing.hGapMd,
                          Expanded(
                            child: AppButton(
                              text: canAfford ? l10n.shop_confirm_purchase : l10n.shop_insufficient_spirit_stones,
                              type: AppButtonType.primary,
                              onPressed: canAfford
                                  ? () {
                                      Navigator.of(context).pop();
                                      _purchaseItemWithQuantity(item, shopService, gameProvider, selectedCount);
                                    }
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 批量购买道具
  void _purchaseItemWithQuantity(ShopItem item, ShopService shopService, GameProvider gameProvider, int quantity) {
    final l10n = AppLocalizations.of(context)!;
    AudioService().playClickSound();
    
    debugPrint('🛒 开始批量购买: ${item.name} x$quantity');
    
    final price = item.cheapestPrice;
    if (price == null) {
      _showPurchaseFailDialog(l10n.shop_item_price_error);
      return;
    }
    
    final totalCost = price.actualPrice * quantity;
    
    // 预先检查是否有足够的灵石
    if (gameProvider.player!.spiritStones < totalCost) {
      _showPurchaseFailDialog(l10n.shop_insufficient_spirit_stones);
      return;
    }
    
    // 一次性扣除所有费用
    gameProvider.player!.spiritStones -= totalCost;
    debugPrint('🛒 一次性扣除 $totalCost 灵石，剩余: ${gameProvider.player!.spiritStones}');
    
    // 直接添加所有道具到背包
    gameProvider.purchaseItemFromShop(item.name, quantity);
    
    // 保存游戏数据
    gameProvider.saveGameData();
    
    // 播放购买音效
    AudioService().playCoinsSound();
    
    _showPurchaseSuccessDialog(item, PurchaseResult(
      success: true,
      message: l10n.shop_purchase_success_toast,
      itemData: {'quantity': quantity},
    ));
    
    debugPrint('🛒 批量购买道具完成: ${item.name} x$quantity');
  }
}
