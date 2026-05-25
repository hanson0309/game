import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'shop.g.dart';

// Currency type enum
enum CurrencyType {
  spiritStones,  // Spirit stones
  jadePearls,    // Jade pearls (premium currency)
  contribution,  // Contribution points
}

// Shop item type enum
enum ShopItemType {
  equipment,     // Equipment
  technique,     // Technique
  consumable,    // Consumable
  material,      // Material
  special,       // Special item
}

// Item rarity
enum ItemRarity {
  common,        // Common (white)
  uncommon,      // Uncommon (green)
  rare,          // Rare (blue)
  epic,          // Epic (purple)
  legendary,     // Legendary (orange)
  mythic,        // Mythic (red)
}

// Item price
@JsonSerializable()
class ItemPrice {
  final CurrencyType currency;
  final int amount;
  final double? discount; // Discount, 0.8 means 20% off

  ItemPrice({
    required this.currency,
    required this.amount,
    this.discount,
  });

  factory ItemPrice.fromJson(Map<String, dynamic> json) => _$ItemPriceFromJson(json);
  Map<String, dynamic> toJson() => _$ItemPriceToJson(this);

  // Get actual price
  int get actualPrice {
    if (discount != null) {
      return (amount * discount!).round();
    }
    return amount;
  }

  // Get currency display name
  String get currencyName {
    switch (currency) {
      case CurrencyType.spiritStones:
        return 'Spirit Stones';
      case CurrencyType.jadePearls:
        return 'Jade Pearls';
      case CurrencyType.contribution:
        return 'Contribution Points';
    }
  }

  // Get price display text
  String get displayText {
    final price = actualPrice;
    if (discount != null && discount! < 1.0) {
      return '$price $currencyName (${(discount! * 100).round()}% off)';
    }
    return '$price $currencyName';
  }
}

// Shop item
@JsonSerializable()
class ShopItem {
  final String id;
  final String name;
  final String description;
  final ShopItemType type;
  final ItemRarity rarity;
  final List<ItemPrice> prices; // Support multiple currencies
  final String? iconPath;
  final Map<String, dynamic>? itemData; // Item specific data
  final int maxStock; // Max stock, -1 means unlimited
  final int refreshHours; // Refresh time (hours), 0 means no refresh
  final List<String> prerequisites; // Purchase prerequisites
  final int playerLevelRequired; // Required player level
  final bool isLimited; // Whether limited time item
  final DateTime? availableUntil; // Available until

  ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    required this.prices,
    this.iconPath,
    this.itemData,
    this.maxStock = -1,
    this.refreshHours = 0,
    this.prerequisites = const [],
    this.playerLevelRequired = 0,
    this.isLimited = false,
    this.availableUntil,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) => _$ShopItemFromJson(json);
  Map<String, dynamic> toJson() => _$ShopItemToJson(this);

  // Get rarity color
  Color get rarityColor {
    switch (rarity) {
      case ItemRarity.common:
        return const Color(0xFF9E9E9E); // Gray
      case ItemRarity.uncommon:
        return const Color(0xFF4CAF50); // Green
      case ItemRarity.rare:
        return const Color(0xFF2196F3); // Blue
      case ItemRarity.epic:
        return const Color(0xFF9C27B0); // Purple
      case ItemRarity.legendary:
        return const Color(0xFFFF9800); // Orange
      case ItemRarity.mythic:
        return const Color(0xFFF44336); // Red
    }
  }

  // Get rarity text
  String get rarityText {
    switch (rarity) {
      case ItemRarity.common:
        return 'Common';
      case ItemRarity.uncommon:
        return 'Uncommon';
      case ItemRarity.rare:
        return 'Rare';
      case ItemRarity.epic:
        return 'Epic';
      case ItemRarity.legendary:
        return 'Legendary';
      case ItemRarity.mythic:
        return 'Mythic';
    }
  }

  // Get cheapest price
  ItemPrice? get cheapestPrice {
    if (prices.isEmpty) return null;
    return prices.reduce((a, b) => a.actualPrice < b.actualPrice ? a : b);
  }
}

// Shop type
enum ShopType {
  general,       // General shop
  equipment,     // Equipment shop
  technique,     // Technique shop
  consumable,    // Consumable shop
  limited,       // Limited shop
  contribution,  // Contribution shop
}

// Shop
@JsonSerializable()
class Shop {
  final String id;
  final String name;
  final String description;
  final ShopType type;
  final List<String> itemIds; // Item ID list
  final int refreshHours; // Shop refresh time
  final bool isUnlocked; // Whether unlocked
  final List<String> unlockConditions; // Unlock conditions
  final int playerLevelRequired; // Required player level

  Shop({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.itemIds,
    this.refreshHours = 24,
    this.isUnlocked = true,
    this.unlockConditions = const [],
    this.playerLevelRequired = 0,
  });

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);
  Map<String, dynamic> toJson() => _$ShopToJson(this);
}

// Player shop data
@JsonSerializable()
class PlayerShopData {
  final String shopId;
  Map<String, int> purchaseCount; // Item ID -> purchase count
  DateTime? lastRefresh; // Last refresh time
  Map<String, int> currentStock; // Current stock

  PlayerShopData({
    required this.shopId,
    this.purchaseCount = const {},
    this.lastRefresh,
    this.currentStock = const {},
  });

  factory PlayerShopData.fromJson(Map<String, dynamic> json) => _$PlayerShopDataFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerShopDataToJson(this);

  // Get item purchase count
  int getPurchaseCount(String itemId) {
    return purchaseCount[itemId] ?? 0;
  }

  // Add purchase count
  void addPurchase(String itemId, int count) {
    purchaseCount = Map.from(purchaseCount);
    purchaseCount[itemId] = getPurchaseCount(itemId) + count;
  }

  // Get current stock
  int getCurrentStock(String itemId, int maxStock) {
    if (maxStock == -1) return -1; // Unlimited stock
    return currentStock[itemId] ?? maxStock;
  }

  // Reduce stock
  void reduceStock(String itemId, int count) {
    currentStock = Map.from(currentStock);
    final current = currentStock[itemId] ?? 0;
    currentStock[itemId] = (current - count).clamp(0, 999999);
  }

  // Check if needs refresh
  bool needsRefresh(int refreshHours) {
    if (refreshHours <= 0) return false;
    if (lastRefresh == null) return true;

    final now = DateTime.now();
    final refreshTime = lastRefresh!.add(Duration(hours: refreshHours));
    return now.isAfter(refreshTime);
  }

  // Refresh shop
  void refresh(List<ShopItem> items) {
    lastRefresh = DateTime.now();
    currentStock = {};

    // Reset stock
    for (final item in items) {
      if (item.maxStock > 0) {
        currentStock[item.id] = item.maxStock;
      }
    }
  }
}

// Purchase result
class PurchaseResult {
  final bool success;
  final String message;
  final Map<String, dynamic>? itemData;

  PurchaseResult({
    required this.success,
    required this.message,
    this.itemData,
  });
}
