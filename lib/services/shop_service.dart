import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shop.dart';
import '../models/player.dart';
import '../services/audio_service.dart';
import '../utils/game_icons.dart';

class ShopService extends ChangeNotifier {
  List<Shop> _shops = [];
  List<ShopItem> _allItems = [];
  Map<String, PlayerShopData> _playerShopData = {};

  List<Shop> get shops => _shops;
  List<ShopItem> get allItems => _allItems;

  // Initialize shop system
  Future<void> initializeShops() async {
    try {
      debugPrint('🏪 Initializing shop system...');
      _initializeShopData();
      await _loadPlayerShopData();
      _refreshExpiredShops();
      debugPrint('🏪 Shop system initialized: ${_shops.length} shops, ${_allItems.length} items');
    } catch (e) {
      debugPrint('🏪 Shop system initialization failed: $e');
    }
  }

  // Initialize shop data
  void _initializeShopData() {
    // Create items
    _allItems = [
      // Equipment
      ShopItem(
        id: 'wooden_sword',
        name: 'Wooden Sword',
        description: 'A simple wooden sword, suitable for beginners',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 100),
        ],
        iconPath: GameIcons.getIconPath('Wooden Sword'),
        itemData: {
          'equipmentType': 'weapon',
          'attack': 10,
          'durability': 100,
        },
        maxStock: 5,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'iron_sword',
        name: 'Iron Sword',
        description: 'A sharp iron sword, more durable than wooden swords',
        type: ShopItemType.equipment,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 500),
        ],
        iconPath: GameIcons.getIconPath('Iron Sword'),
        itemData: {
          'equipmentType': 'weapon',
          'attack': 25,
          'durability': 200,
        },
        maxStock: 3,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      ShopItem(
        id: 'cloth_armor',
        name: 'Cloth Armor',
        description: 'Simple cloth armor, provides basic protection',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 150),
        ],
        iconPath: GameIcons.getIconPath('Cloth Armor'),
        itemData: {
          'equipmentType': 'armor',
          'defense': 8,
          'durability': 150,
        },
        maxStock: 4,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'leather_armor',
        name: 'Leather Armor',
        description: 'Leather armor, light and durable',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 400),
        ],
        iconPath: GameIcons.getIconPath('Leather Armor'),
        itemData: {
          'equipmentType': 'armor',
          'defense': 15,
          'durability': 250,
        },
        maxStock: 3,
        refreshHours: 24,
        playerLevelRequired: 1,
      ),

      ShopItem(
        id: 'steel_armor',
        name: 'Steel Armor',
        description: 'Sturdy steel armor, provides excellent protection',
        type: ShopItemType.equipment,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 800),
        ],
        iconPath: GameIcons.getIconPath('Steel Armor'),
        itemData: {
          'equipmentType': 'armor',
          'defense': 20,
          'durability': 300,
        },
        maxStock: 2,
        refreshHours: 24,
        playerLevelRequired: 3,
      ),

      // Techniques
      ShopItem(
        id: 'basic_cultivation_manual',
        name: 'Basic Breathing Technique',
        description: 'The most basic cultivation technique, improves cultivation efficiency',
        type: ShopItemType.technique,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 200),
        ],
        itemData: {
          'techniqueId': 'basic_cultivation', // Corresponds to technique system ID
        },
        maxStock: -1, // Unlimited stock
      ),

      ShopItem(
        id: 'qi_gathering_manual',
        name: 'Qi Gathering Art',
        description: 'Gathers heaven and earth spiritual energy, greatly increases cultivation speed',
        type: ShopItemType.technique,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 800),
        ],
        itemData: {
          'techniqueId': 'qi_gathering',
        },
        maxStock: -1,
        playerLevelRequired: 3,
      ),

      ShopItem(
        id: 'spirit_strike_manual',
        name: 'Spirit Strike',
        description: 'Condenses spiritual power for attack',
        type: ShopItemType.technique,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 500),
        ],
        itemData: {
          'techniqueId': 'spirit_strike',
        },
        maxStock: -1,
      ),

      ShopItem(
        id: 'flame_burst_manual',
        name: 'Flame Burst',
        description: 'Releases powerful flame attacks',
        type: ShopItemType.technique,
        rarity: ItemRarity.epic,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 2000),
        ],
        itemData: {
          'techniqueId': 'flame_burst',
        },
        maxStock: 1,
        refreshHours: 168, // Weekly refresh
        playerLevelRequired: 5,
      ),

      ShopItem(
        id: 'meditation_manual',
        name: 'Meditation Art',
        description: 'Restores mana through meditation',
        type: ShopItemType.technique,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 400),
        ],
        itemData: {
          'techniqueId': 'meditation',
        },
        maxStock: -1,
      ),

      ShopItem(
        id: 'iron_body_manual',
        name: 'Indestructible Vajra Body',
        description: 'Strengthens the body, increases defense',
        type: ShopItemType.technique,
        rarity: ItemRarity.legendary,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 5000),
        ],
        itemData: {
          'techniqueId': 'iron_body',
        },
        maxStock: 1,
        refreshHours: 336, // Bi-weekly refresh
        playerLevelRequired: 10,
      ),

      // Consumables
      ShopItem(
        id: 'healing_pill',
        name: 'Healing Pill',
        description: 'A pill that quickly restores health',
        type: ShopItemType.consumable,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 50),
        ],
        iconPath: GameIcons.getIconPath('Healing Pill'),
        itemData: {
          'healAmount': 100,
          'stackable': true,
        },
        maxStock: 10,
        refreshHours: 12,
      ),

      ShopItem(
        id: 'spirit_pill',
        name: 'Spirit Restoration Pill',
        description: 'A pill that quickly restores mana',
        type: ShopItemType.consumable,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 60),
        ],
        iconPath: GameIcons.getIconPath('Spirit Restoration Pill'),
        itemData: {
          'manaAmount': 50,
          'stackable': true,
        },
        maxStock: 10,
        refreshHours: 12,
      ),

      ShopItem(
        id: 'exp_pill',
        name: 'Experience Pill',
        description: 'Grants a large amount of cultivation experience when consumed',
        type: ShopItemType.consumable,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 300),
        ],
        iconPath: GameIcons.getIconPath('Experience Pill'),
        itemData: {
          'expAmount': 500,
          'stackable': true,
        },
        maxStock: 5,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      // Materials
      ShopItem(
        id: 'beast_hide',
        name: 'Beast Hide',
        description: 'Hide from a beast, can be used to craft leather armor',
        type: ShopItemType.material,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 15),
        ],
        iconPath: GameIcons.materials['Beast Hide'],
        maxStock: 20,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'beast_bone',
        name: 'Beast Bone',
        description: 'Bones from a beast, can be used to craft weapons and accessories',
        type: ShopItemType.material,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 25),
        ],
        iconPath: GameIcons.materials['Beast Bone'],
        maxStock: 15,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'beast_fang',
        name: 'Beast Fang',
        description: 'Sharp fangs from a beast, can be used to craft offensive equipment',
        type: ShopItemType.material,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 40),
        ],
        iconPath: GameIcons.materials['Beast Fang'],
        maxStock: 10,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'spirit_stone_fragment',
        name: 'Spirit Stone Fragment',
        description: 'Fragment of a spirit stone, still contains weak spiritual energy',
        type: ShopItemType.material,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 30),
        ],
        iconPath: GameIcons.materials['Spirit Stone Fragment'],
        maxStock: 30,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'spirit_herbs',
        name: 'Spirit Herbs',
        description: 'Herbs containing spiritual energy, can be used to craft support equipment',
        type: ShopItemType.material,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 50),
        ],
        iconPath: GameIcons.materials['Spirit Herbs'],
        maxStock: 12,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'beast_blood',
        name: 'Beast Blood Essence',
        description: 'Blood essence from a high-level beast, contains powerful energy',
        type: ShopItemType.material,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 150),
        ],
        iconPath: GameIcons.materials['Beast Blood Essence'],
        maxStock: 5,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      ShopItem(
        id: 'magic_crystal',
        name: 'Magic Crystal',
        description: 'Crystallized demonic power, can be used to craft spell equipment',
        type: ShopItemType.material,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 180),
        ],
        iconPath: GameIcons.materials['Magic Crystal'],
        maxStock: 5,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      ShopItem(
        id: 'elemental_essence',
        name: 'Elemental Essence',
        description: 'Pure elemental energy, can be used to craft elemental equipment',
        type: ShopItemType.material,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 200),
        ],
        iconPath: GameIcons.materials['Elemental Essence'],
        maxStock: 4,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      ShopItem(
        id: 'pill_fragment',
        name: 'Pill Fragment',
        description: 'Fragment of a broken pill, still retains some medicinal power',
        type: ShopItemType.material,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 120),
        ],
        iconPath: GameIcons.materials['Pill Fragment'],
        maxStock: 6,
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      // Ring equipment
      ShopItem(
        id: 'bronze_ring',
        name: 'Bronze Ring',
        description: 'A simple bronze ring that provides basic mana enhancement',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 150),
        ],
        iconPath: GameIcons.getIconPath('Bronze Ring'),
        itemData: {
          'equipmentType': 'ring',
          'mana': 20,
        },
        maxStock: 3,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'spirit_ring',
        name: 'Spirit Ring',
        description: 'A ring containing spiritual power, enhances cultivation effects',
        type: ShopItemType.equipment,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 1200),
        ],
        iconPath: GameIcons.getIconPath('Spirit Ring'),
        itemData: {
          'equipmentType': 'ring',
          'mana': 60,
          'cultivation_speed': 1.1,
        },
        maxStock: 2,
        refreshHours: 48,
        playerLevelRequired: 2,
      ),

      // Necklace equipment
      ShopItem(
        id: 'jade_necklace',
        name: 'Jade Necklace',
        description: 'A smooth jade necklace that calms the mind and enhances defense',
        type: ShopItemType.equipment,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 400),
        ],
        iconPath: GameIcons.getIconPath('Jade Necklace'),
        itemData: {
          'equipmentType': 'necklace',
          'defense': 15,
          'health': 40,
        },
        maxStock: 2,
        refreshHours: 24,
        playerLevelRequired: 1,
      ),

      // Boots equipment
      ShopItem(
        id: 'cloth_boots',
        name: 'Cloth Boots',
        description: 'Simple cloth boots, light and comfortable',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 120),
        ],
        iconPath: GameIcons.getIconPath('Cloth Boots'),
        itemData: {
          'equipmentType': 'boots',
          'defense': 5,
        },
        maxStock: 4,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'wind_boots',
        name: 'Wind Boots',
        description: 'Boots imbued with wind power, increases movement and evasion',
        type: ShopItemType.equipment,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 1000),
        ],
        iconPath: GameIcons.getIconPath('Wind Boots'),
        itemData: {
          'equipmentType': 'boots',
          'defense': 25,
          'dodge_rate': 0.08,
        },
        maxStock: 1,
        refreshHours: 48,
        playerLevelRequired: 2,
      ),

      // Belt equipment
      ShopItem(
        id: 'leather_belt',
        name: 'Leather Belt',
        description: 'A durable leather belt that provides extra protection',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 180),
        ],
        iconPath: GameIcons.getIconPath('Leather Belt'),
        itemData: {
          'equipmentType': 'belt',
          'defense': 8,
          'health': 25,
        },
        maxStock: 3,
        refreshHours: 24,
      ),

      // Gloves equipment
      ShopItem(
        id: 'cloth_gloves',
        name: 'Cloth Gloves',
        description: 'Simple cloth gloves that protect the hands',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 100),
        ],
        iconPath: GameIcons.getIconPath('Cloth Gloves'),
        itemData: {
          'equipmentType': 'gloves',
          'attack': 5,
          'defense': 3,
        },
        maxStock: 4,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'iron_gauntlets',
        name: 'Iron Gauntlets',
        description: 'Sturdy iron gauntlets that greatly increase attack and defense',
        type: ShopItemType.equipment,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 600),
        ],
        iconPath: GameIcons.getIconPath('Iron Gauntlets'),
        itemData: {
          'equipmentType': 'gloves',
          'attack': 18,
          'defense': 12,
        },
        maxStock: 2,
        refreshHours: 24,
        playerLevelRequired: 1,
      ),

      // Helmet equipment
      ShopItem(
        id: 'cloth_hat',
        name: 'Cloth Hat',
        description: 'A simple cloth hat that provides basic protection',
        type: ShopItemType.equipment,
        rarity: ItemRarity.common,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 130),
        ],
        iconPath: GameIcons.getIconPath('Cloth Hat'),
        itemData: {
          'equipmentType': 'helmet',
          'defense': 6,
          'health': 20,
        },
        maxStock: 3,
        refreshHours: 24,
      ),

      ShopItem(
        id: 'iron_helmet',
        name: 'Iron Helmet',
        description: 'A sturdy iron helmet that effectively protects the head',
        type: ShopItemType.equipment,
        rarity: ItemRarity.uncommon,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 700),
        ],
        iconPath: GameIcons.getIconPath('Iron Helmet'),
        itemData: {
          'equipmentType': 'helmet',
          'defense': 22,
          'health': 60,
        },
        maxStock: 2,
        refreshHours: 24,
        playerLevelRequired: 1,
      ),

      // Rune equipment
      ShopItem(
        id: 'power_rune',
        name: 'Power Rune',
        description: 'A mysterious rune containing the source of power, greatly increases attack',
        type: ShopItemType.equipment,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 1500),
        ],
        iconPath: GameIcons.getIconPath('Power Rune'),
        itemData: {
          'equipmentType': 'rune',
          'attack': 45,
          'critical_rate': 0.08,
        },
        maxStock: 1,
        refreshHours: 72,
        playerLevelRequired: 2,
      ),

      // Gem equipment
      ShopItem(
        id: 'ruby_gem',
        name: 'Ruby',
        description: 'A blazing ruby that enhances attack and critical strike',
        type: ShopItemType.equipment,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 1300),
        ],
        iconPath: GameIcons.getIconPath('Ruby'),
        itemData: {
          'equipmentType': 'gem',
          'attack': 35,
          'critical_rate': 0.12,
        },
        maxStock: 1,
        refreshHours: 72,
        playerLevelRequired: 2,
      ),

      ShopItem(
        id: 'sapphire_gem',
        name: 'Sapphire',
        description: 'A deep sapphire that enhances mana and defense',
        type: ShopItemType.equipment,
        rarity: ItemRarity.rare,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 1300),
        ],
        iconPath: GameIcons.getIconPath('Sapphire'),
        itemData: {
          'equipmentType': 'gem',
          'defense': 30,
          'mana': 70,
        },
        maxStock: 1,
        refreshHours: 72,
        playerLevelRequired: 2,
      ),

      // Special items
      ShopItem(
        id: 'lucky_charm',
        name: 'Lucky Charm',
        description: 'A mysterious charm that increases the chance of obtaining rare items',
        type: ShopItemType.special,
        rarity: ItemRarity.epic,
        prices: [
          ItemPrice(currency: CurrencyType.spiritStones, amount: 5000),
        ],
        itemData: {
          'luckBonus': 0.1,
          'duration': 3600, // 1 hour
        },
        maxStock: 1,
        refreshHours: 168, // Weekly refresh
        playerLevelRequired: 10,
      ),
    ];

    // Create shops
    _shops = [
      Shop(
        id: 'general_shop',
        name: 'General Store',
        description: 'A shop selling various basic items',
        type: ShopType.general,
        itemIds: [
          'wooden_sword',
          'cloth_armor',
          'healing_pill',
          'spirit_pill',
          'basic_cultivation_manual',
          'cloth_boots',
          'cloth_gloves',
          'cloth_hat',
          'leather_belt',
          'bronze_ring',
        ],
        refreshHours: 24,
      ),

      Shop(
        id: 'weapon_shop',
        name: 'Weapon Shop',
        description: 'A shop specializing in weapons and equipment',
        type: ShopType.equipment,
        itemIds: [
          'wooden_sword',
          'iron_sword',
          'leather_armor',
          'steel_armor',
          'iron_gauntlets',
          'iron_helmet',
          'jade_necklace',
          'wind_boots',
          'spirit_ring',
        ],
        refreshHours: 24,
        playerLevelRequired: 2,
      ),

      Shop(
        id: 'technique_pavilion',
        name: 'Technique Pavilion',
        description: 'A place that houses various technique manuals',
        type: ShopType.technique,
        itemIds: [
          'basic_cultivation_manual',
          'advanced_sword_technique',
        ],
        refreshHours: 168, // Weekly refresh
        playerLevelRequired: 3,
      ),

      Shop(
        id: 'alchemy_shop',
        name: 'Alchemy Shop',
        description: 'A shop selling various pills',
        type: ShopType.consumable,
        itemIds: [
          'healing_pill',
          'spirit_pill',
          'exp_pill',
        ],
        refreshHours: 12,
      ),

      Shop(
        id: 'rare_goods',
        name: 'Rare Treasures Pavilion',
        description: 'A mysterious shop selling rare items',
        type: ShopType.limited,
        itemIds: [
          'lucky_charm',
          'advanced_sword_technique',
          'power_rune',
          'ruby_gem',
          'sapphire_gem',
        ],
        refreshHours: 168,
        playerLevelRequired: 8,
      ),
    ];
  }

  // Get shop
  Shop? getShop(String shopId) {
    try {
      return _shops.firstWhere((shop) => shop.id == shopId);
    } catch (e) {
      return null;
    }
  }

  // Get item
  ShopItem? getItem(String itemId) {
    try {
      return _allItems.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }

  // Get available shop items
  List<ShopItem> getShopItems(String shopId, Player player) {
    final shop = getShop(shopId);
    if (shop == null) return [];

    return shop.itemIds
        .map((id) => getItem(id))
        .where((item) => item != null && _canPlayerBuyItem(item!, player))
        .cast<ShopItem>()
        .toList();
  }

  // Check if player can buy item
  bool _canPlayerBuyItem(ShopItem item, Player player) {
    // Check level requirement
    if (player.level < item.playerLevelRequired) return false;

    // Check if expired
    if (item.isLimited && item.availableUntil != null) {
      if (DateTime.now().isAfter(item.availableUntil!)) return false;
    }

    // Check stock
    final shopData = _getPlayerShopData(item.id);
    final currentStock = shopData.getCurrentStock(item.id, item.maxStock);
    if (currentStock == 0) return false;

    return true;
  }

  // Get player shop data
  PlayerShopData _getPlayerShopData(String shopId) {
    return _playerShopData[shopId] ??= PlayerShopData(shopId: shopId);
  }

  // Purchase item
  PurchaseResult purchaseItem(String itemId, Player player, {int quantity = 1}) {
    final item = getItem(itemId);
    if (item == null) {
      return PurchaseResult(success: false, message: 'Item does not exist');
    }

    // Check purchase conditions
    if (!_canPlayerBuyItem(item, player)) {
      return PurchaseResult(success: false, message: 'Purchase requirements not met');
    }

    // Check stock
    final shopData = _getPlayerShopData(itemId);
    final currentStock = shopData.getCurrentStock(itemId, item.maxStock);
    if (currentStock != -1 && currentStock < quantity) {
      return PurchaseResult(success: false, message: 'Insufficient stock');
    }

    // Check price and currency
    final price = item.cheapestPrice;
    if (price == null) {
      return PurchaseResult(success: false, message: 'Item price error');
    }

    final totalCost = price.actualPrice * quantity;
    if (!_hasEnoughCurrency(player, price.currency, totalCost)) {
      return PurchaseResult(success: false, message: 'Insufficient ${price.currencyName}');
    }

    // Deduct currency
    _deductCurrency(player, price.currency, totalCost);

    // Reduce stock
    if (currentStock != -1) {
      shopData.reduceStock(itemId, quantity);
    }

    // Record purchase
    shopData.addPurchase(itemId, quantity);

    // Handle by item type
    if (item.type == ShopItemType.material) {
      // Materials: add to player material inventory
      player.addMaterial(itemId, quantity);
      debugPrint('🏪 Purchased material: ${item.name} x$quantity');
    } else {
      // Other types: log (handled by caller)
      debugPrint('🏪 Purchased item: ${item.name} x$quantity');
    }

    // Save data
    _savePlayerShopData();

    // Play purchase sound
    AudioService().playCoinsSound();

    debugPrint('🏪 Purchase successful: ${item.name} x$quantity, cost ${price.displayText}');

    return PurchaseResult(
      success: true,
      message: 'Purchase successful! Item added to inventory',
      itemData: {'itemId': itemId, 'quantity': quantity},
    );
  }

  // Check if has enough currency
  bool _hasEnoughCurrency(Player player, CurrencyType currency, int amount) {
    switch (currency) {
      case CurrencyType.spiritStones:
        return player.spiritStones >= amount;
      case CurrencyType.jadePearls:
        // TODO: Implement jade pearl system
        return false;
      case CurrencyType.contribution:
        // TODO: Implement contribution point system
        return false;
    }
  }

  // Deduct currency
  void _deductCurrency(Player player, CurrencyType currency, int amount) {
    switch (currency) {
      case CurrencyType.spiritStones:
        player.spiritStones = (player.spiritStones - amount).clamp(0, 999999999);
        break;
      case CurrencyType.jadePearls:
        // TODO: Implement jade pearl system
        break;
      case CurrencyType.contribution:
        // TODO: Implement contribution point system
        break;
    }
  }

  // Apply consumable effect
  void _applyConsumableEffect(Map<String, dynamic> itemData, Player player, int quantity) {
    if (itemData.containsKey('healAmount')) {
      final healAmount = (itemData['healAmount'] as int) * quantity;
      player.currentHealth = (player.currentHealth + healAmount).clamp(0, player.actualMaxHealth);
      debugPrint('🏪 Restored health: $healAmount');
    }

    if (itemData.containsKey('manaAmount')) {
      final manaAmount = (itemData['manaAmount'] as int) * quantity;
      player.currentMana = (player.currentMana + manaAmount).clamp(0, player.actualMaxMana);
      debugPrint('🏪 Restored mana: $manaAmount');
    }

    if (itemData.containsKey('expAmount')) {
      final expAmount = (itemData['expAmount'] as int) * quantity;
      player.addExp(expAmount);
      debugPrint('🏪 Gained experience: $expAmount');
    }
  }

  // Refresh expired shops
  void _refreshExpiredShops() {
    for (final shop in _shops) {
      final shopData = _getPlayerShopData(shop.id);
      if (shopData.needsRefresh(shop.refreshHours)) {
        final shopItems = shop.itemIds.map((id) => getItem(id)).where((item) => item != null).cast<ShopItem>().toList();
        shopData.refresh(shopItems);
        debugPrint('🏪 Refreshed shop: ${shop.name}');
      }
    }
  }

  // Get shop statistics
  Map<String, dynamic> getShopStatistics() {
    return {
      'totalShops': _shops.length,
      'totalItems': _allItems.length,
      'availableShops': _shops.where((shop) => shop.isUnlocked).length,
    };
  }

  // Save player shop data
  Future<void> _savePlayerShopData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataJson = _playerShopData.map((key, value) => MapEntry(key, value.toJson()));
      await prefs.setString('player_shop_data', jsonEncode(dataJson));
    } catch (e) {
      debugPrint('Failed to save shop data: $e');
    }
  }

  // Load player shop data
  Future<void> _loadPlayerShopData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataJson = prefs.getString('player_shop_data');

      if (dataJson != null) {
        final dataMap = jsonDecode(dataJson) as Map<String, dynamic>;
        _playerShopData = dataMap.map((key, value) =>
          MapEntry(key, PlayerShopData.fromJson(value))
        );
      }
    } catch (e) {
      debugPrint('Failed to load shop data: $e');
      _playerShopData = {};
    }
  }
}
