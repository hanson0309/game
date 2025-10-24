import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop.dart';
import '../models/player.dart';
import '../models/cultivation_realm.dart';
import '../services/shop_service.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';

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
    return SwipeBackScaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      appBar: AppBar(
        title: const Text(
          '修仙商店',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF1a1a1a),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFe94560),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          isScrollable: true,
          tabs: const [
            Tab(text: '杂货铺'),
            Tab(text: '兵器坊'),
            Tab(text: '功法阁'),
            Tab(text: '丹药房'),
            Tab(text: '奇珍阁'),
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
    final shop = shopService.getShop(shopId);
    final player = gameProvider.player;
    
    if (shop == null || player == null) {
      return _buildEmptyState('商店暂时关闭');
    }

    // 检查商店是否解锁
    if (player.level < shop.playerLevelRequired) {
      return _buildLockedShop(shop);
    }

    final items = shopService.getShopItems(shopId, player);
    
    if (items.isEmpty) {
      return _buildEmptyState('商店暂时没有商品\n请稍后再来看看');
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.3)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getShopIcon(shop.type),
                color: const Color(0xFFe94560),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                shop.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildCurrencyDisplay(player),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            shop.description,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyDisplay(Player player) {
    return Row(
      children: [
        const Icon(Icons.diamond, color: Colors.blue, size: 16),
        const SizedBox(width: 4),
        Text(
          '${player.spiritStones}',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildItemCard(ShopItem item, ShopService shopService, GameProvider gameProvider) {
    final player = gameProvider.player!;
    final price = item.cheapestPrice;
    final canAfford = price != null && _canPlayerAfford(player, price);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.rarityColor.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 商品标题和稀有度
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildItemTypeIcon(item.type),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              color: item.rarityColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              _buildRarityBadge(item.rarity),
            ],
          ),

          const SizedBox(height: 12),

          // 商品属性
          if (item.itemData != null)
            _buildItemStats(item.itemData!),

          const SizedBox(height: 12),

          // 价格和购买按钮
          Row(
            children: [
              if (price != null) ...[
                Icon(
                  _getCurrencyIcon(price.currency),
                  color: _getCurrencyColor(price.currency),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  price.displayText,
                  style: TextStyle(
                    color: canAfford ? Colors.white : Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const Spacer(),
              ElevatedButton(
                onPressed: canAfford 
                    ? () {
                        if (item.type == ShopItemType.consumable) {
                          // 道具类型显示批量购买对话框
                          _showBatchPurchaseDialog(item, shopService, gameProvider);
                        } else {
                          // 装备类型直接购买
                          _purchaseItem(item, shopService, gameProvider);
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAfford 
                      ? const Color(0xFFe94560) 
                      : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(canAfford ? '购买' : '买不起'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemTypeIcon(ShopItemType type) {
    IconData icon;
    Color color;
    
    switch (type) {
      case ShopItemType.equipment:
        icon = Icons.shield;
        color = Colors.orange;
        break;
      case ShopItemType.technique:
        icon = Icons.book;
        color = Colors.purple;
        break;
      case ShopItemType.consumable:
        icon = Icons.local_pharmacy;
        color = Colors.green;
        break;
      case ShopItemType.material:
        icon = Icons.build;
        color = Colors.brown;
        break;
      case ShopItemType.special:
        icon = Icons.star;
        color = Colors.yellow;
        break;
    }

    return Icon(icon, color: color, size: 20);
  }

  Widget _buildRarityBadge(ItemRarity rarity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getRarityColor(rarity).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getRarityColor(rarity)),
      ),
      child: Text(
        _getRarityText(rarity),
        style: TextStyle(
          color: _getRarityColor(rarity),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildItemStats(Map<String, dynamic> itemData) {
    final stats = <Widget>[];
    
    itemData.forEach((key, value) {
      String displayKey = key;
      String displayValue = value.toString();
      
      switch (key) {
        case 'attack':
          displayKey = '攻击力';
          break;
        case 'defense':
          displayKey = '防御力';
          break;
        case 'durability':
          displayKey = '耐久度';
          break;
        case 'healAmount':
          displayKey = '恢复生命';
          break;
        case 'manaAmount':
          displayKey = '恢复法力';
          break;
        case 'expAmount':
          displayKey = '经验值';
          break;
        case 'expBonus':
          displayKey = '经验加成';
          displayValue = '${(double.parse(value.toString()) * 100).round()}%';
          break;
        case 'attackBonus':
          displayKey = '攻击加成';
          displayValue = '${(double.parse(value.toString()) * 100).round()}%';
          break;
      }
      
      if (displayKey != key) {
        stats.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Text(
                  '$displayKey: ',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
                Text(
                  displayValue,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            '${shop.name}已锁定',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '需要达到${_getLevelName(shop.playerLevelRequired)}才能解锁',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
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
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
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
        return Colors.blue;
      case CurrencyType.jadePearls:
        return Colors.green;
      case CurrencyType.contribution:
        return Colors.purple;
    }
  }

  Color _getRarityColor(ItemRarity rarity) {
    switch (rarity) {
      case ItemRarity.common:
        return Colors.grey;
      case ItemRarity.uncommon:
        return Colors.green;
      case ItemRarity.rare:
        return Colors.blue;
      case ItemRarity.epic:
        return Colors.purple;
      case ItemRarity.legendary:
        return Colors.orange;
      case ItemRarity.mythic:
        return Colors.red;
    }
  }

  String _getRarityText(ItemRarity rarity) {
    switch (rarity) {
      case ItemRarity.common:
        return '普通';
      case ItemRarity.uncommon:
        return '不凡';
      case ItemRarity.rare:
        return '稀有';
      case ItemRarity.epic:
        return '史诗';
      case ItemRarity.legendary:
        return '传说';
      case ItemRarity.mythic:
        return '神话';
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
            _showPurchaseFailDialog('学习功法失败：可能已经学会该功法');
          }
          return;
        } else {
          debugPrint('⚠️ 功法商品缺少techniqueId: ${item.name}');
          _showPurchaseFailDialog('功法数据错误');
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            const Text(
              '购买成功！',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '成功购买：${item.name}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              '物品已添加到背包中',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              '确定',
              style: TextStyle(color: Color(0xFFe94560)),
            ),
          ),
        ],
      ),
    );
  }

  void _showPurchaseFailDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text(
              '购买失败',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              '确定',
              style: TextStyle(color: Color(0xFFe94560)),
            ),
          ),
        ],
      ),
    );
  }

  void _showTechniqueLearnedDialog(ShopItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Row(
          children: [
            const Icon(Icons.auto_stories, color: Colors.purple),
            const SizedBox(width: 8),
            const Text(
              '学习成功！',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '成功学习：${item.name}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              '功法已添加到功法列表中',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: TextStyle(color: Colors.purple[200], fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              '确定',
              style: TextStyle(color: Colors.purple),
            ),
          ),
        ],
      ),
    );
  }

  // 显示批量购买对话框
  void _showBatchPurchaseDialog(ShopItem item, ShopService shopService, GameProvider gameProvider) {
    final price = item.cheapestPrice;
    if (price == null) return;

    int selectedCount = 1;
    final maxAffordable = (gameProvider.player!.spiritStones / price.actualPrice).floor();
    final maxCount = maxAffordable > 10 ? 10 : maxAffordable; // 限制最多一次购买10个
    
    if (maxCount <= 0) {
      _showPurchaseFailDialog('灵石不足');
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
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2a2a3a),
                      Color(0xFF1a1a2a),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFe94560).withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFe94560).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 标题区域
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [const Color(0xFFe94560).withOpacity(0.2), Colors.purple.withOpacity(0.2)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFe94560).withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildItemTypeIcon(item.type),
                            const SizedBox(width: 8),
                            Text(
                              '购买 ${item.name}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // 当前灵石显示
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.diamond, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '当前灵石: ${gameProvider.player!.spiritStones}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // 购买数量选择
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFe94560).withOpacity(0.1),
                              Colors.purple.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFe94560).withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '购买数量: $selectedCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 15),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: const Color(0xFFe94560),
                                inactiveTrackColor: Colors.grey.withOpacity(0.3),
                                thumbColor: const Color(0xFFe94560),
                                overlayColor: const Color(0xFFe94560).withOpacity(0.2),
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
                      const SizedBox(height: 20),
                      
                      // 费用预览
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.withOpacity(0.1),
                              Colors.orange.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.amber.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.diamond,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '总费用: $totalCost 灵石',
                              style: TextStyle(
                                color: canAfford ? Colors.amber : Colors.red,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // 按钮区域
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.grey.withOpacity(0.3), Colors.grey.withOpacity(0.1)],
                                ),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: TextButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: const Text(
                                  '取消',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: canAfford 
                                    ? const LinearGradient(colors: [Color(0xFFe94560), Colors.purple])
                                    : LinearGradient(colors: [Colors.grey, Colors.grey.shade600]),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: canAfford ? [
                                  BoxShadow(
                                    color: const Color(0xFFe94560).withOpacity(0.3),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ] : null,
                              ),
                              child: ElevatedButton(
                                onPressed: canAfford ? () {
                                  Navigator.of(context).pop();
                                  _purchaseItemWithQuantity(item, shopService, gameProvider, selectedCount);
                                } : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: Text(
                                  canAfford ? '确定购买' : '灵石不足',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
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
    AudioService().playClickSound();
    
    debugPrint('🛒 开始批量购买: ${item.name} x$quantity');
    
    final price = item.cheapestPrice;
    if (price == null) {
      _showPurchaseFailDialog('商品价格错误');
      return;
    }
    
    final totalCost = price.actualPrice * quantity;
    
    // 预先检查是否有足够的灵石
    if (gameProvider.player!.spiritStones < totalCost) {
      _showPurchaseFailDialog('灵石不足，需要 $totalCost 灵石');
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
      message: '购买成功！',
      itemData: {'quantity': quantity},
    ));
    
    debugPrint('🛒 批量购买道具完成: ${item.name} x$quantity');
  }
}
