import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/player.dart';
import '../models/equipment_item.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';

class CharacterInfoScreen extends StatefulWidget {
  const CharacterInfoScreen({super.key});

  @override
  State<CharacterInfoScreen> createState() => _CharacterInfoScreenState();
}

class _CharacterInfoScreenState extends State<CharacterInfoScreen> with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();
    // 初始化浮动动画
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));
    
    // 开始循环动画
    _floatingController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SwipeBackScaffold(
      backgroundColor: const Color(0xFF0a0a1a),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final player = gameProvider.player!;
          
          return Stack(
            children: [
              // 背景图片
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/backgrounds/info_background.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // 主要内容
              Column(
                children: [
                  // 顶部区域 - 返回按钮和等级
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // 返回按钮
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 28),
                          ),
                          const Spacer(),
                          // 背包按钮
                          IconButton(
                            onPressed: () => _showInventory(context),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.amber.withOpacity(0.2),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.backpack,
                                color: Colors.amber,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 等级信息
                          Text(
                            '${player.currentRealm.name} ${((player.currentExp / player.currentRealm.maxExp) * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.cyan,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 人物区域 - 减少空间
                  Expanded(
                    flex: 8,
                    child: _buildCharacterArea(context, player),
                  ),
                  // 血条和蓝条
                  _buildHealthManaBar(context, player, gameProvider),
                  // 属性信息区域 - 增加空间
                  Expanded(
                    flex: 3,
                    child: _buildAttributesArea(context, player, gameProvider),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // 显示背包界面
  void _showInventory(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
              content: Container(
                width: double.maxFinite,
                height: 400,
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      // 标签栏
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
                      // 标签内容
                      Expanded(
                        child: TabBarView(
                          children: [
                            // 装备标签
                            _buildEquipmentTab(context),
                            // 道具标签
                            _buildItemsTab(context),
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
      },
    );
  }

  // 装备标签内容
  Widget _buildEquipmentTab(BuildContext context) {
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
        
        // 合并相同装备并计算数量
        final Map<String, List<EquipmentItem>> groupedEquipment = {};
        for (final item in gameProvider.globalInventory) {
          final key = '${item.name}_${item.attackBonus}_${item.defenseBonus}_${item.healthBonus}_${item.manaBonus}';
          groupedEquipment.putIfAbsent(key, () => []).add(item);
        }
        
        return ListView(
          children: groupedEquipment.entries
              .map((entry) => _buildGroupedEquipmentItem(context, entry.value))
              .toList(),
        );
      },
    );
  }

  // 构建合并后的装备组
  Widget _buildGroupedEquipmentItem(BuildContext context, List<EquipmentItem> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    
    final item = items.first; // 使用第一个作为代表
    final count = items.length; // 数量
    
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        // 检查是否已装备（检查是否有任何一个在装备槽中）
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
                    // 装备图标区域（带数量显示）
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
                        // 数量显示（右上角）
                        if (count > 1)
                          Positioned(
                            top: 2,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37), // 金黄色背景
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFB8860B), width: 1), // 深金色边框
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'x${count}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    
                    // 装备信息区域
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
                          // 装备属性显示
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

  // 构建背包中的装备项（保留原方法以备其他地方使用）
  Widget _buildInventoryEquipmentItem(BuildContext context, EquipmentItem item) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final isEquipped = gameProvider.equippedItems.contains(item);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                item.color.withOpacity(0.15),
                item.color.withOpacity(0.08),
                Colors.black.withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: isEquipped ? Colors.green.withOpacity(0.6) : item.color.withOpacity(0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: isEquipped ? Colors.green.withOpacity(0.3) : item.color.withOpacity(0.2),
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
                // 装备图标区域
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        item.color.withOpacity(0.4),
                        item.color.withOpacity(0.2),
                      ],
                    ),
                    border: Border.all(
                      color: item.color.withOpacity(0.6),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: item.color.withOpacity(0.4),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    item.icon,
                    color: item.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // 装备信息区域
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: item.color.withOpacity(0.5),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          if (isEquipped) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.green, Colors.lightGreen],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.3),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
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
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // 装备属性显示
                      Row(
                        children: [
                          if (item.attackBonus > 0) ...[
                            Icon(Icons.flash_on, color: Colors.red, size: 14),
                            Text(
                              '+${item.attackBonus.toInt()}',
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (item.defenseBonus > 0) ...[
                            Icon(Icons.shield, color: Colors.blue, size: 14),
                            Text(
                              '+${item.defenseBonus.toInt()}',
                              style: const TextStyle(color: Colors.blue, fontSize: 12),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (item.healthBonus > 0) ...[
                            Icon(Icons.favorite, color: Colors.green, size: 14),
                            Text(
                              '+${item.healthBonus.toInt()}',
                              style: const TextStyle(color: Colors.green, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                // 状态指示区域
                if (isEquipped)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.green, Colors.lightGreen],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 20,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          item.color.withOpacity(0.2),
                          item.color.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: item.color.withOpacity(0.4),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'x1',
                      style: TextStyle(
                        color: item.color,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 道具标签内容
  Widget _buildItemsTab(BuildContext context) {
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
            return _buildInventoryItem(context, itemName, count, gameProvider);
          }).toList(),
        );
      },
    );
  }

  // 构建背包物品
  Widget _buildInventoryItem(BuildContext context, String name, int count, GameProvider gameProvider) {
    // 根据道具名称获取描述、图标和颜色
    String description;
    IconData icon;
    Color color;
    
    switch (name) {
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
      onTap: () => _useItem(context, name, gameProvider),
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
              // 道具图标区域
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
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // 道具信息区域
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: color.withOpacity(0.5),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              
              // 数量显示区域
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.2),
                      color.withOpacity(0.1),
                    ],
                  ),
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
              
              // 使用按钮指示
              const SizedBox(width: 8),
              Icon(
                Icons.touch_app,
                color: Colors.white.withOpacity(0.5),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 使用道具
  void _useItem(BuildContext context, String itemName, GameProvider gameProvider) {
    // 特殊处理灵石和功法卷轴
    if (itemName == '灵石') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('灵石是货币，不能直接使用'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    if (itemName == '功法卷轴' || itemName == '基础修炼手册') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('功法卷轴需要在功法页面使用'),
          backgroundColor: Colors.purple,
        ),
      );
      return;
    }
    
    // 制作材料不能直接使用
    final craftingMaterials = ['灵草', '血莲', '蓝晶', '铁矿', '钢材', '魔晶'];
    if (craftingMaterials.contains(itemName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$itemName 是制作材料，请在丹堂或铁匠铺使用'),
          backgroundColor: Colors.brown,
        ),
      );
      return;
    }

    // 显示使用确认对话框
    _showUseItemDialog(context, itemName, gameProvider);
  }

  // 显示道具使用确认对话框
  void _showUseItemDialog(BuildContext context, String itemName, GameProvider gameProvider) {
    final maxCount = gameProvider.getItemCount(itemName);
    if (maxCount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$itemName 数量不足'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    int selectedCount = 1;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 320,
                constraints: const BoxConstraints(
                  maxHeight: 600, // 增加最大高度限制
                ),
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
                    color: Colors.blue.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      // 标题区域
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue.withOpacity(0.2), Colors.purple.withOpacity(0.2)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getItemIcon(itemName),
                              color: _getItemColor(itemName),
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '使用 $itemName',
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
                      
                      // 拥有数量显示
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
                            const Icon(Icons.inventory, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '当前拥有: $maxCount 个',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // 使用数量选择
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.blue.withOpacity(0.1),
                              Colors.purple.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blue.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '使用数量: $selectedCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 15),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: Colors.blue,
                                inactiveTrackColor: Colors.grey.withOpacity(0.3),
                                thumbColor: Colors.blue,
                                overlayColor: Colors.blue.withOpacity(0.2),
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
                      
                      // 效果预览
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _getItemColor(itemName).withOpacity(0.15),
                              _getItemColor(itemName).withOpacity(0.08),
                              Colors.black.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getItemColor(itemName).withOpacity(0.4),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _getItemColor(itemName).withOpacity(0.2),
                              blurRadius: 8,
                              spreadRadius: 1,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // 效果标题
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _getItemColor(itemName).withOpacity(0.3),
                                        _getItemColor(itemName).withOpacity(0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _getItemColor(itemName).withOpacity(0.5),
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: _getItemColor(itemName),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  '使用效果',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // 效果描述
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    _getItemColor(itemName).withOpacity(0.2),
                                    _getItemColor(itemName).withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _getItemColor(itemName).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getItemIcon(itemName),
                                    color: _getItemColor(itemName),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  _getItemEffectDescription(itemName, selectedCount),
                                ],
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
                                gradient: const LinearGradient(
                                  colors: [Colors.blue, Colors.purple],
                                ),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.3),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _confirmUseItem(context, itemName, selectedCount, gameProvider);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: const Text(
                                  '确定使用',
                                  style: TextStyle(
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
            ),
            );
          },
        );
      },
    );
  }

  // 获取道具效果描述
  Widget _getItemEffectDescription(String itemName, int count) {
    String effect = '';
    Color color = Colors.white70;
    
    switch (itemName) {
      case '疗伤丹':
        effect = '恢复 ${100 * count} 点生命值';
        color = Colors.red;
        break;
      case '回灵丹':
        effect = '恢复 ${80 * count} 点法力值';
        color = Colors.blue;
        break;
      case '经验丹':
        effect = '获得 ${50 * count} 点经验值';
        color = Colors.yellow;
        break;
      default:
        effect = '使用效果未知';
    }
    
    return Text(
      effect,
      style: TextStyle(color: color, fontSize: 14),
      textAlign: TextAlign.center,
    );
  }

  // 获取道具图标
  IconData _getItemIcon(String itemName) {
    switch (itemName) {
      case '疗伤丹':
        return Icons.healing;
      case '回灵丹':
        return Icons.water_drop;
      case '经验丹':
        return Icons.star;
      case '灵石':
        return Icons.diamond;
      case '基础修炼手册':
        return Icons.menu_book;
      default:
        return Icons.help;
    }
  }

  // 获取道具颜色
  Color _getItemColor(String itemName) {
    switch (itemName) {
      case '疗伤丹':
        return Colors.red;
      case '回灵丹':
        return Colors.blue;
      case '经验丹':
        return Colors.yellow;
      case '灵石':
        return Colors.amber;
      case '基础修炼手册':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // 确认使用道具
  void _confirmUseItem(BuildContext context, String itemName, int count, GameProvider gameProvider) {
    int successCount = 0;
    
    for (int i = 0; i < count; i++) {
      final success = gameProvider.useItem(itemName);
      if (success) {
        successCount++;
      } else {
        break; // 如果使用失败（数量不足），停止继续使用
      }
    }
    
    if (successCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('成功使用了 $successCount 个 $itemName'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('使用 $itemName 失败'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildCharacterArea(BuildContext context, Player player) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10), // 减少边距
      child: Stack(
        children: [
          // 人物图片 - 居中显示，占据更大空间，带浮动效果
          Center(
            child: AnimatedBuilder(
              animation: _floatingAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _floatingAnimation.value),
                  child: Image.asset(
                    'assets/images/characters/character_stand.png',
                    height: 500, // 设置更大的高度
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // 如果图片加载失败，显示默认图标
                      return Icon(
                        Icons.person,
                        size: 400,
                        color: Colors.cyan.withOpacity(0.8),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // 左侧装备槽位 - 绝对定位
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 80,
              child: _buildSideSlots(context, true),
            ),
          ),
          // 右侧装备槽位 - 绝对定位
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 80,
              child: _buildSideSlots(context, false),
            ),
          ),
          // 右侧一键装备按钮 - 独立定位
          Positioned(
            right: 7,
            bottom: 20,
            child: Container(
              width: 65,
              height: 30,
              child: Consumer<GameProvider>(
                builder: (context, gameProvider, child) {
                  return ElevatedButton(
                    onPressed: () => _autoEquipAll(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.withOpacity(0.8),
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

  // 构建左右两侧的装备槽位
  Widget _buildSideSlots(BuildContext context, bool isLeft) {
    List<Widget> children = List.generate(4, (index) {
      final slotIndex = isLeft ? index : index + 4;
      return Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final equippedItem = gameProvider.equippedItems[slotIndex];
          
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 20),
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: equippedItem != null 
                    ? equippedItem.color.withOpacity(0.6)
                    : Colors.white.withOpacity(0.3),
                width: 2,
              ),
              color: equippedItem != null 
                  ? equippedItem.color.withOpacity(0.1)
                  : Colors.black.withOpacity(0.2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _handleSlotTap(context, slotIndex),
                child: Center(
                  child: equippedItem != null
                      ? Icon(
                          equippedItem.icon,
                          color: equippedItem.color,
                          size: 24,
                        )
                      : Icon(
                          Icons.add,
                          color: Colors.white.withOpacity(0.5),
                          size: 20,
                        ),
                ),
              ),
            ),
          );
        },
      );
    });


    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  // 处理装备槽位点击
  void _handleSlotTap(BuildContext context, int slotIndex) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final equippedItem = gameProvider.equippedItems[slotIndex];
    
    if (equippedItem != null) {
      // 如果已有装备，显示装备详情和卸载选项
      _showEquippedItemDialog(context, slotIndex, equippedItem);
    } else {
      // 如果没有装备，显示装备选择界面
      _showEquipmentSelection(context, slotIndex);
    }
  }

  // 显示已装备物品的详情对话框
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
              Icon(
                item.icon,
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('装备已卸载'),
                    backgroundColor: Colors.orange,
                  ),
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

  // 显示装备选择对话框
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
              content: Container(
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

  // 构建可选择的装备项
  Widget _buildSelectableEquipmentItem(BuildContext context, EquipmentItem item, int slotIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(
          color: item.color.withOpacity(0.3),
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
              color: item.color.withOpacity(0.2),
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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('已装备: ${item.name}'),
                  backgroundColor: Colors.green,
                ),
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

  Widget _buildHealthManaBar(BuildContext context, Player player, GameProvider gameProvider) {
    final totalMaxHealth = player.actualMaxHealth + gameProvider.equipmentHealthBonus;
    final totalMaxMana = player.actualMaxMana + gameProvider.equipmentManaBonus;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Column(
        children: [
          // 血条
          _buildBar(
            '生命值',
            player.currentHealth,
            totalMaxHealth,
            Colors.red,
            Colors.red.withOpacity(0.3),
            Icons.favorite,
          ),
          const SizedBox(height: 8),
          // 蓝条
          _buildBar(
            '法力值',
            player.currentMana,
            totalMaxMana,
            Colors.blue,
            Colors.blue.withOpacity(0.3),
            Icons.auto_awesome,
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double current, double max, Color color, Color backgroundColor, IconData icon) {
    final percentage = max > 0 ? current / max : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '${current.toStringAsFixed(0)}/${max.toStringAsFixed(0)}',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: backgroundColor,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttributesArea(BuildContext context, Player player, GameProvider gameProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildAttributesSection(player, gameProvider),
            const SizedBox(height: 16),
            _buildCultivationSection(player),
            const SizedBox(height: 16),
            _buildResourcesSection(player),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesSection(Player player, GameProvider gameProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.brown.shade50,
        border: Border.all(
          color: Colors.brown.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '属性',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildAttributeRow('总战力', (player.totalPower + gameProvider.equipmentAttackBonus + gameProvider.equipmentDefenseBonus).toStringAsFixed(0), Colors.amber, Icons.star),
          _buildEnhancedAttributeRow('攻击力', player.actualAttack, gameProvider.equipmentAttackBonus, Colors.red, Icons.flash_on),
          _buildEnhancedAttributeRow('防御力', player.actualDefense, gameProvider.equipmentDefenseBonus, Colors.blue, Icons.security),
        ],
      ),
    );
  }

  Widget _buildCultivationSection(Player player) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.brown.shade50,
        border: Border.all(
          color: Colors.brown.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '修炼信息',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildAttributeRow('当前经验', '${player.currentExp}/${player.currentRealm.maxExp}', Colors.yellow, Icons.star),
          _buildAttributeRow('总经验', player.totalExp.toString(), Colors.orange, Icons.trending_up),
          _buildAttributeRow('修炼点', player.cultivationPoints.toString(), Colors.purple, Icons.auto_awesome),
          const SizedBox(height: 12),
          // 升级进度条
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '升级进度',
                    style: TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${(player.levelProgress * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(color: Colors.cyan, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: Colors.grey.withOpacity(0.3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: player.levelProgress,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      gradient: const LinearGradient(
                        colors: [Colors.cyan, Colors.blue],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesSection(Player player) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.brown.shade50,
        border: Border.all(
          color: Colors.brown.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '资源',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildAttributeRow('灵石', player.spiritStones.toString(), Colors.amber, Icons.diamond),
          _buildAttributeRow('已学功法', player.learnedTechniques.length.toString(), Colors.purple, Icons.menu_book),
        ],
      ),
    );
  }

  Widget _buildAttributeRow(String label, String value, Color valueColor, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: valueColor, size: 16),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // 增强属性行 - 显示基础属性和装备加成
  Widget _buildEnhancedAttributeRow(String label, double baseValue, double equipmentBonus, Color valueColor, IconData icon) {
    final totalValue = baseValue + equipmentBonus;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: valueColor, size: 16),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                totalValue.toStringAsFixed(1),
                style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (equipmentBonus > 0)
                Text(
                  '${baseValue.toStringAsFixed(1)} + ${equipmentBonus.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: Colors.green.withOpacity(0.8),
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // 一键装备所有可装备的装备
  void _autoEquipAll(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    
    if (player == null) return;
    
    int equippedCount = 0;
    List<String> equippedItems = [];
    
    // 遍历背包中的所有装备
    for (final item in List.from(gameProvider.globalInventory)) {
      // 检查是否已经装备了这个物品
      bool alreadyEquipped = gameProvider.equippedItems.any((equipped) => 
        equipped != null && equipped.id == item.id && equipped.name == item.name);
      
      if (alreadyEquipped) continue;
      
      // 根据装备类型找到合适的槽位
      int? targetSlot = _findBestSlotForItem(item, gameProvider);
      
      if (targetSlot != null) {
        // 装备物品
        gameProvider.equipItem(item, targetSlot);
        equippedCount++;
        equippedItems.add(item.name);
        
        // 限制一次最多装备8件（避免过多操作）
        if (equippedCount >= 8) break;
      }
    }
    
    // 显示装备结果
    if (equippedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✨ 一键装备完成！装备了 $equippedCount 件装备'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('💡 没有找到可装备的装备'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
  
  // 为装备找到最佳槽位
  int? _findBestSlotForItem(EquipmentItem item, GameProvider gameProvider) {
    // 根据装备名称和属性判断装备类型，然后分配到合适的槽位
    // 槽位分配：0-3左侧，4-7右侧
    
    // 武器类装备 - 优先右上角槽位
    if (item.name.contains('剑') || item.name.contains('刀') || item.name.contains('枪') || item.attackBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 防具类装备 - 优先左侧槽位
    if (item.name.contains('甲') || item.name.contains('盾') || item.name.contains('护') || item.defenseBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 法术类装备 - 优先右侧槽位
    if (item.name.contains('法') || item.name.contains('帽') || item.name.contains('冠') || item.manaBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 饰品类装备 - 优先左侧槽位
    if (item.name.contains('项链') || item.name.contains('戒指') || item.name.contains('护符') || item.healthBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 如果没有找到特定类型的槽位，找任意空槽位
    for (int slot = 0; slot < 8; slot++) {
      if (gameProvider.equippedItems[slot] == null) return slot;
    }
    
    return null; // 没有空槽位
  }

  // 获取装备颜色
  Color _getEquipmentColor(EquipmentItem item) {
    // 根据装备属性决定颜色
    if (item.attackBonus > 20 || item.defenseBonus > 20 || item.healthBonus > 50 || item.manaBonus > 30) {
      return Colors.purple; // 紫色 - 史诗装备
    } else if (item.attackBonus > 10 || item.defenseBonus > 10 || item.healthBonus > 25 || item.manaBonus > 15) {
      return Colors.blue; // 蓝色 - 稀有装备
    } else if (item.attackBonus > 5 || item.defenseBonus > 5 || item.healthBonus > 10 || item.manaBonus > 5) {
      return Colors.green; // 绿色 - 优秀装备
    } else {
      return Colors.grey; // 灰色 - 普通装备
    }
  }

  // 获取装备图标
  IconData _getEquipmentIcon(EquipmentItem item) {
    // 根据装备名称或属性决定图标
    final name = item.name.toLowerCase();
    if (name.contains('剑') || name.contains('刀') || name.contains('weapon')) {
      return Icons.local_fire_department; // 武器图标
    } else if (name.contains('甲') || name.contains('盾') || name.contains('armor')) {
      return Icons.shield; // 防具图标
    } else if (name.contains('法杖') || name.contains('staff')) {
      return Icons.auto_awesome; // 法杖图标
    } else if (name.contains('戒指') || name.contains('ring')) {
      return Icons.circle; // 戒指图标
    } else if (name.contains('项链') || name.contains('necklace')) {
      return Icons.favorite; // 项链图标
    } else {
      return Icons.inventory; // 默认装备图标
    }
  }

  // 显示装备组详情对话框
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
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showEquipmentSelection(context, 0); // 装备到第一个槽位
            },
            child: const Text('装备', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }
}
