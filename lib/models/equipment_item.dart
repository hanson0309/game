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
    // Accessory type (check first to avoid misclassification)
    if (name.contains('项链') || name.contains('戒指') || name.contains('护符') ||
        name.contains('符文') || name.contains('宝石') || name.contains('玉佩') ||
        name.contains('腰带')) {
      return EquipmentType.accessory;
    }

    // Weapon type
    if (name.contains('剑') || name.contains('刀') || name.contains('枪') ||
        name.contains('斧') || name.contains('锤') || name.contains('弓')) {
      return EquipmentType.weapon;
    }

    // Shoes type
    if (name.contains('鞋') || name.contains('靴')) {
      return EquipmentType.shoes;
    }

    // Hat type
    if (name.contains('帽') || name.contains('冠') || name.contains('盔')) {
      return EquipmentType.hat;
    }

    // Bracers/gloves type
    if (name.contains('腕') || name.contains('手套') || name.contains('护手')) {
      return EquipmentType.gloves;
    }

    // Armor/clothing type
    if (name.contains('甲') || name.contains('衣') || name.contains('袍') || name.contains('盾')) {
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
    if (name.contains('剑') || name.contains('刀') || name.contains('枪')) {
      icon = Icons.flash_on;
      color = Colors.red;
    } else if (name.contains('甲') || name.contains('盾') || name.contains('护')) {
      icon = Icons.shield;
      color = Colors.blue;
    } else if (name.contains('帽') || name.contains('冠') || name.contains('法')) {
      icon = Icons.auto_awesome;
      color = Colors.purple;
    } else if (name.contains('靴') || name.contains('鞋')) {
      icon = Icons.directions_run;
      color = Colors.brown;
    } else if (name.contains('项链') || name.contains('戒指') || name.contains('护符') || name.contains('符文') || name.contains('宝石')) {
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
