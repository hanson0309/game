import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../utils/game_icons.dart';

// Equipment type enum
enum EquipmentType {
  weapon,    // Weapon
  armor,     // Armor/Clothing
  shoes,     // Shoes
  hat,       // Hat
  gloves,    // Bracers/Gloves
  accessory, // Accessory (other)
}

// Equipment quality enum
enum EquipmentQuality {
  common,    // Common (white) 15-24
  uncommon,  // Uncommon (green) 25-34
  rare,      // Rare (blue) 35-44
  epic,      // Epic (purple) 45-54
  legendary, // Legendary (orange) 55+
}

// Equipment item data class
class EquipmentItem {
  final String name;
  final String description;
  final IconData? icon; // Keep for backward compatibility
  final String? iconPath; // New: image path
  final Color color;
  final int id;
  final double attackBonus;
  final double defenseBonus;
  final double healthBonus;
  final double manaBonus;
  final EquipmentQuality quality; // New: equipment quality
  final EquipmentType type; // New: equipment type

  EquipmentItem(
    this.name,
    this.description,
    this.icon,
    this.color,
    this.id, {
    this.iconPath,
    this.attackBonus = 0,
    this.defenseBonus = 0,
    this.healthBonus = 0,
    this.manaBonus = 0,
    EquipmentQuality? quality,
    EquipmentType? type,
  }) : quality = quality ?? _calculateQuality(attackBonus, defenseBonus, healthBonus, manaBonus),
       type = type ?? _detectType(name, attackBonus, defenseBonus, manaBonus);

  // Calculate quality based on attribute values
  static EquipmentQuality _calculateQuality(double attack, double defense, double health, double mana) {
    final maxValue = [attack, defense, health, mana].reduce((a, b) => a > b ? a : b);

    if (maxValue >= 55) return EquipmentQuality.legendary;
    if (maxValue >= 45) return EquipmentQuality.epic;
    if (maxValue >= 35) return EquipmentQuality.rare;
    if (maxValue >= 25) return EquipmentQuality.uncommon;
    return EquipmentQuality.common;
  }

  // Detect equipment type based on name and attributes
  static EquipmentType _detectType(String name, double attack, double defense, double mana) {
    final lowerName = name.toLowerCase();

    // Accessory type (check first to avoid misclassification)
    if (lowerName.contains('necklace') || lowerName.contains('ring') || lowerName.contains('amulet') ||
        lowerName.contains('rune') || lowerName.contains('gem') || lowerName.contains('jade') ||
        lowerName.contains('belt') || lowerName.contains('talisman') || lowerName.contains('pendant') ||
        lowerName.contains('项链') || lowerName.contains('戒指') || lowerName.contains('护符') ||
        lowerName.contains('符文') || lowerName.contains('宝石') || lowerName.contains('玉佩') ||
        lowerName.contains('腰带')) {
      return EquipmentType.accessory;
    }

    // Weapon type
    if (lowerName.contains('sword') || lowerName.contains('blade') || lowerName.contains('dagger') ||
        lowerName.contains('axe') || lowerName.contains('hammer') || lowerName.contains('bow') ||
        lowerName.contains('staff') || lowerName.contains('halberd') || lowerName.contains('spear') ||
        lowerName.contains('剑') || lowerName.contains('刀') || lowerName.contains('枪') ||
        lowerName.contains('斧') || lowerName.contains('锤') || lowerName.contains('弓')) {
      return EquipmentType.weapon;
    }

    // Shoes type
    if (lowerName.contains('boots') || lowerName.contains('shoes') || lowerName.contains('鞋') || lowerName.contains('靴')) {
      return EquipmentType.shoes;
    }

    // Hat type
    if (lowerName.contains('hat') || lowerName.contains('helmet') || lowerName.contains('crown') || lowerName.contains('帽') || lowerName.contains('冠') || lowerName.contains('盔')) {
      return EquipmentType.hat;
    }

    // Bracers/gloves type
    if (lowerName.contains('gloves') || lowerName.contains('gauntlets') || lowerName.contains('bracers') || lowerName.contains('腕') || lowerName.contains('手套') || lowerName.contains('护手')) {
      return EquipmentType.gloves;
    }

    // Armor/clothing type
    if (lowerName.contains('armor') || lowerName.contains('robe') || lowerName.contains('shield') || lowerName.contains('cloth') ||
        lowerName.contains('甲') || lowerName.contains('衣') || lowerName.contains('袍') || lowerName.contains('盾')) {
      return EquipmentType.armor;
    }

    // Determine by attributes
    if (attack > defense && attack > mana) {
      return EquipmentType.weapon;
    } else if (defense > attack && defense > mana) {
      return EquipmentType.armor;
    } else if (mana > attack && mana > defense) {
      return EquipmentType.hat;
    }

    // Default to accessory
    return EquipmentType.accessory;
  }

  // Get quality color
  Color get qualityColor {
    switch (quality) {
      case EquipmentQuality.common:
        return Colors.grey[400]!;
      case EquipmentQuality.uncommon:
        return Colors.green;
      case EquipmentQuality.rare:
        return Colors.blue;
      case EquipmentQuality.epic:
        return Colors.purple;
      case EquipmentQuality.legendary:
        return Colors.orange;
    }
  }

  // Get quality name
  String get qualityName {
    switch (quality) {
      case EquipmentQuality.common:
        return 'Common';
      case EquipmentQuality.uncommon:
        return 'Uncommon';
      case EquipmentQuality.rare:
        return 'Rare';
      case EquipmentQuality.epic:
        return 'Epic';
      case EquipmentQuality.legendary:
        return 'Legendary';
    }
  }

  // Get equipment type name
  String get typeName {
    switch (type) {
      case EquipmentType.weapon:
        return 'Weapon';
      case EquipmentType.armor:
        return 'Armor';
      case EquipmentType.shoes:
        return 'Shoes';
      case EquipmentType.hat:
        return 'Hat';
      case EquipmentType.gloves:
        return 'Bracers';
      case EquipmentType.accessory:
        return 'Accessory';
    }
  }

  // Get display name (including quality)
  String get displayName => '[$qualityName] $name';

  // Calculate total equipment power (for comparing equipment)
  double get totalPower {
    return attackBonus + defenseBonus + (healthBonus / 10) + (manaBonus / 5);
  }


  // Create equipment item from shop data
  factory EquipmentItem.fromShopData(String name, String description, int id, Map<String, dynamic>? shopData) {
    // Try to get image path from GameIcons
    String? iconPath = GameIcons.getIconPath(name);

    // Set icon and color based on equipment name (as fallback)
    IconData icon = Icons.shield;
    Color color = Colors.grey;

    // Get attributes from shop data, use defaults if not available
    double attackBonus = 0;
    double defenseBonus = 0;
    double healthBonus = 0;
    double manaBonus = 0;

    if (shopData != null) {
      // Use attribute values directly from shop data
      attackBonus = (shopData['attack'] as num?)?.toDouble() ?? 0;
      defenseBonus = (shopData['defense'] as num?)?.toDouble() ?? 0;
      healthBonus = (shopData['health'] as num?)?.toDouble() ?? 0;
      manaBonus = (shopData['mana'] as num?)?.toDouble() ?? 0;
    }

    // Set icon and color based on equipment name
    final lowerName = name.toLowerCase();
    if (lowerName.contains('sword') || lowerName.contains('blade') || lowerName.contains('dagger') || lowerName.contains('剑') || lowerName.contains('刀') || lowerName.contains('枪')) {
      icon = Icons.flash_on;
      color = Colors.red;
    } else if (lowerName.contains('armor') || lowerName.contains('shield') || lowerName.contains('robe') || lowerName.contains('甲') || lowerName.contains('盾') || lowerName.contains('护')) {
      icon = Icons.shield;
      color = Colors.blue;
    } else if (lowerName.contains('hat') || lowerName.contains('helmet') || lowerName.contains('staff') || lowerName.contains('帽') || lowerName.contains('冠') || lowerName.contains('法')) {
      icon = Icons.auto_awesome;
      color = Colors.purple;
    } else if (lowerName.contains('boots') || lowerName.contains('shoes') || lowerName.contains('靴') || lowerName.contains('鞋')) {
      icon = Icons.directions_run;
      color = Colors.brown;
    } else if (lowerName.contains('necklace') || lowerName.contains('ring') || lowerName.contains('amulet') || lowerName.contains('rune') || lowerName.contains('gem') || lowerName.contains('项链') || lowerName.contains('戒指') || lowerName.contains('护符') || lowerName.contains('符文') || lowerName.contains('宝石')) {
      icon = Icons.circle;
      color = Colors.amber;
    }

    // Generate attribute-based description
    String attributeDescription = '';
    List<String> attributes = [];

    if (attackBonus > 0) {
      attributes.add('Attack +${attackBonus.toInt()}');
    }
    if (defenseBonus > 0) {
      attributes.add('Defense +${defenseBonus.toInt()}');
    }
    if (healthBonus > 0) {
      attributes.add('Health +${healthBonus.toInt()}');
    }
    if (manaBonus > 0) {
      attributes.add('Mana +${manaBonus.toInt()}');
    }

    attributeDescription = attributes.isNotEmpty ? attributes.join(', ') : 'No special attributes';

    return EquipmentItem(
      name,
      attributeDescription, // Use attribute description instead of original description
      icon,
      color,
      id,
      iconPath: iconPath,
      attackBonus: attackBonus,
      defenseBonus: defenseBonus,
      healthBonus: healthBonus,
      manaBonus: manaBonus,
    );
  }

  // Create equipment item from shop item (keep old method for compatibility)
  factory EquipmentItem.fromShopItem(String name, String description, int id) {
    return EquipmentItem.fromShopData(name, description, id, null);
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'iconCodePoint': icon?.codePoint,
      'iconPath': iconPath,
      'colorValue': color.value,
      'id': id,
      'attackBonus': attackBonus,
      'defenseBonus': defenseBonus,
      'healthBonus': healthBonus,
      'manaBonus': manaBonus,
      'quality': quality.index,
      'type': type.index,  // Add type field
    };
  }

  // Create from JSON
  factory EquipmentItem.fromJson(Map<String, dynamic> json) {
    // Add debug logging
    final attackBonus = json['attackBonus']?.toDouble() ?? 0;
    final defenseBonus = json['defenseBonus']?.toDouble() ?? 0;
    final healthBonus = json['healthBonus']?.toDouble() ?? 0;
    final manaBonus = json['manaBonus']?.toDouble() ?? 0;

    // Check for abnormal values
    if (attackBonus > 10000 || defenseBonus > 10000 || healthBonus > 100000 || manaBonus > 100000) {
      debugPrint('⚠️ Abnormal equipment data: ${json['name']} - Attack:$attackBonus, Defense:$defenseBonus, Health:$healthBonus, Mana:$manaBonus');
    }

    IconData? icon;
    if (json['iconCodePoint'] != null) {
      icon = IconData(json['iconCodePoint'], fontFamily: 'MaterialIcons');
    }

    // If no iconPath, try to get from GameIcons
    String? iconPath = json['iconPath'];
    if (iconPath == null && json['name'] != null) {
      iconPath = GameIcons.getIconPath(json['name']);
    }

    // Get quality
    EquipmentQuality? quality;
    if (json['quality'] != null) {
      quality = EquipmentQuality.values[json['quality']];
    }

    // Get type
    EquipmentType? type;
    if (json['type'] != null) {
      type = EquipmentType.values[json['type']];
    }

    // Fix equipment type in old saves (re-detect)
    final name = json['name'] ?? '';
    type = _detectType(name, attackBonus, defenseBonus, manaBonus);

    return EquipmentItem(
      json['name'],
      json['description'],
      icon,
      Color(json['colorValue']),
      json['id'],
      iconPath: iconPath,
      attackBonus: attackBonus.clamp(0, 10000),
      defenseBonus: defenseBonus.clamp(0, 10000),
      healthBonus: healthBonus.clamp(0, 100000),
      manaBonus: manaBonus.clamp(0, 100000),
      quality: quality,
      type: type,  // Add type parameter
    );
  }
}
