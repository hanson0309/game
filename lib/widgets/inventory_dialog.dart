import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/equipment_item.dart';
import '../providers/game_provider.dart';
import '../widgets/floating_notification.dart';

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
          backgroundColor: const Color(0xFF1a1a2e),
          title: const Text(
            '背包',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    indicatorColor: Colors.amber,
                    labelColor: Colors.amber,
                    unselectedLabelColor: Colors.black54,
                    tabs: const [
                      Tab(text: '装备'),
                      Tab(text: '道具'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _EquipmentTab(),
                        _ItemsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '关闭',
                style: TextStyle(color: Colors.white70),
              ),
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
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        if (gameProvider.globalInventory.isEmpty) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withOpacity(0.2),
                          Colors.orange.withOpacity(0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: Colors.orange,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '暂无装备',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '去商店购买一些装备吧！',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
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
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                const Color(0xFF2a2a3e).withOpacity(0.8),
                const Color(0xFF1a1a2e).withOpacity(0.9),
              ],
            ),
            border: Border.all(
              color: isEquipped ? Colors.green.withOpacity(0.5) : Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showEquipmentGroupDialog(context, items),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [
                                _getEquipmentColor(item).withOpacity(0.3),
                                _getEquipmentColor(item).withOpacity(0.1),
                              ],
                            ),
                            border: Border.all(
                              color: _getEquipmentColor(item).withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Icon(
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
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFB8860B), width: 1),
                              ),
                              child: Text(
                                'x$count',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: TextStyle(
                                    color: _getEquipmentColor(item),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isEquipped)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '已装备',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (item.attackBonus > 0) ...[
                                Icon(Icons.local_fire_department, color: Colors.red.withOpacity(0.7), size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  '+${item.attackBonus}',
                                  style: TextStyle(color: Colors.red.withOpacity(0.8), fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (item.defenseBonus > 0) ...[
                                Icon(Icons.shield, color: Colors.blue.withOpacity(0.7), size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  '+${item.defenseBonus}',
                                  style: TextStyle(color: Colors.blue.withOpacity(0.8), fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (item.healthBonus > 0) ...[
                                Icon(Icons.favorite, color: Colors.green.withOpacity(0.7), size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  '+${item.healthBonus}',
                                  style: TextStyle(color: Colors.green.withOpacity(0.8), fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (item.manaBonus > 0) ...[
                                Icon(Icons.auto_awesome, color: Colors.purple.withOpacity(0.7), size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  '+${item.manaBonus}',
                                  style: TextStyle(color: Colors.purple.withOpacity(0.8), fontSize: 12),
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

    final item = items.first;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        title: Text(
          '${item.name} (x${items.length})',
          style: TextStyle(
            color: _getEquipmentColor(item),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '数量: ${items.length}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            if (item.attackBonus > 0)
              Text(
                '攻击力: +${item.attackBonus}',
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            if (item.defenseBonus > 0)
              Text(
                '防御力: +${item.defenseBonus}',
                style: const TextStyle(color: Colors.blue, fontSize: 14),
              ),
            if (item.healthBonus > 0)
              Text(
                '生命值: +${item.healthBonus}',
                style: const TextStyle(color: Colors.green, fontSize: 14),
              ),
            if (item.manaBonus > 0)
              Text(
                '法力值: +${item.manaBonus}',
                style: const TextStyle(color: Colors.purple, fontSize: 14),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Color _getEquipmentColor(EquipmentItem item) {
    if (item.attackBonus > 20 || item.defenseBonus > 20 || item.healthBonus > 50 || item.manaBonus > 30) {
      return Colors.purple;
    } else if (item.attackBonus > 10 || item.defenseBonus > 10 || item.healthBonus > 25 || item.manaBonus > 15) {
      return Colors.blue;
    } else if (item.attackBonus > 5 || item.defenseBonus > 5 || item.healthBonus > 10 || item.manaBonus > 5) {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }

  IconData _getEquipmentIcon(EquipmentItem item) {
    final name = item.name.toLowerCase();
    if (name.contains('剑') || name.contains('刀') || name.contains('weapon')) {
      return Icons.local_fire_department;
    } else if (name.contains('甲') || name.contains('盾') || name.contains('armor')) {
      return Icons.shield;
    } else if (name.contains('法杖') || name.contains('staff')) {
      return Icons.auto_awesome;
    } else if (name.contains('戒指') || name.contains('ring')) {
      return Icons.circle;
    } else if (name.contains('项链') || name.contains('necklace')) {
      return Icons.favorite;
    } else {
      return Icons.inventory;
    }
  }
}

class _ItemsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final itemInventory = gameProvider.itemInventory;

        if (itemInventory.isEmpty) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      gradient: LinearGradient(
                        colors: [
                          Colors.grey.withOpacity(0.2),
                          Colors.grey.withOpacity(0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.grey,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '背包空空如也',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '去商店购买一些道具吧！',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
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
    String description;
    IconData icon;
    Color color;

    switch (itemName) {
      case '疗伤丹':
        description = '恢复100点生命值';
        icon = Icons.healing;
        color = Colors.red;
        break;
      case '回灵丹':
        description = '恢复80点法力值';
        icon = Icons.water_drop;
        color = Colors.blue;
        break;
      case '经验丹':
        description = '获得50点经验';
        icon = Icons.star;
        color = Colors.yellow;
        break;
      case '灵石':
        description = '修炼货币';
        icon = Icons.diamond;
        color = Colors.amber;
        break;
      case '功法卷轴':
        description = '学习新功法';
        icon = Icons.article;
        color = Colors.purple;
        break;
      case '基础修炼手册':
        description = '记录基础修炼方法的手册';
        icon = Icons.menu_book;
        color = Colors.purple;
        break;
      default:
        description = '神秘道具';
        icon = Icons.help;
        color = Colors.grey;
    }

    return GestureDetector(
      onTap: () => _useItem(context, itemName),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
              Colors.black.withOpacity(0.1),
            ],
          ),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.3),
                      color.withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(
                    color: color.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemName,
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  'x$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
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
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    if (itemName == '灵石') {
      FloatingNotification.showWarning(
        context,
        '💎 灵石是货币，不能直接使用',
      );
      return;
    }

    if (itemName == '功法卷轴' || itemName == '基础修炼手册') {
      FloatingNotification.showInfo(
        context,
        '📜 功法卷轴需要在功法页面使用',
      );
      return;
    }

    final craftingMaterials = ['灵草', '血莲', '蓝晶', '铁矿', '钢材', '魔晶'];
    if (craftingMaterials.contains(itemName)) {
      FloatingNotification.showWarning(
        context,
        '🧪 $itemName 是制作材料，请在丹堂或铁匠铺使用',
      );
      return;
    }

    Navigator.of(context).pop();
    // Show usage dialog in parent screen
    _showUseItemDialog(context, itemName, gameProvider);
  }

  void _showUseItemDialog(BuildContext context, String itemName, GameProvider gameProvider) {
    // This will be handled by the parent screen
    // For now, just show a simple notification
    FloatingNotification.showInfo(
      context,
      '使用 $itemName',
    );
  }
}
