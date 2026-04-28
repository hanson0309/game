import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../utils/game_icons.dart';

// 装备品质枚举
enum EquipmentQuality {
  common,    // 普通（白色）15-24
  uncommon,  // 精良（绿色）25-34
  rare,      // 稀有（蓝色）35-44
  epic,      // 史诗（紫色）45-54
  legendary, // 传说（橙色）55+
}

// 装备项数据类
class EquipmentItem {
  final String name;
  final String description;
  final IconData? icon; // 保留用于向后兼容
  final String? iconPath; // 新增：图片路径
  final Color color;
  final int id;
  final double attackBonus;
  final double defenseBonus;
  final double healthBonus;
  final double manaBonus;
  final EquipmentQuality quality; // 新增：装备品质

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
  }) : quality = quality ?? _calculateQuality(attackBonus, defenseBonus, healthBonus, manaBonus);

  // 根据属性值计算品质
  static EquipmentQuality _calculateQuality(double attack, double defense, double health, double mana) {
    final maxValue = [attack, defense, health, mana].reduce((a, b) => a > b ? a : b);

    if (maxValue >= 55) return EquipmentQuality.legendary;
    if (maxValue >= 45) return EquipmentQuality.epic;
    if (maxValue >= 35) return EquipmentQuality.rare;
    if (maxValue >= 25) return EquipmentQuality.uncommon;
    return EquipmentQuality.common;
  }

  // 获取品质颜色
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

  // 获取品质名称
  String get qualityName {
    switch (quality) {
      case EquipmentQuality.common:
        return '普通';
      case EquipmentQuality.uncommon:
        return '精良';
      case EquipmentQuality.rare:
        return '稀有';
      case EquipmentQuality.epic:
        return '史诗';
      case EquipmentQuality.legendary:
        return '传说';
    }
  }

  // 获取显示名称（包含品质）
  String get displayName => '[$qualityName] $name';


  // 从商店数据创建装备项
  factory EquipmentItem.fromShopData(String name, String description, int id, Map<String, dynamic>? shopData) {
    // 尝试从 GameIcons 获取图片路径
    String? iconPath = GameIcons.getIconPath(name);

    // 根据装备名称设置图标和颜色（作为后备）
    IconData icon = Icons.shield;
    Color color = Colors.grey;

    // 从商店数据中获取属性，如果没有则使用默认值
    double attackBonus = 0;
    double defenseBonus = 0;
    double healthBonus = 0;
    double manaBonus = 0;

    if (shopData != null) {
      // 直接使用商店数据中的属性值
      attackBonus = (shopData['attack'] as num?)?.toDouble() ?? 0;
      defenseBonus = (shopData['defense'] as num?)?.toDouble() ?? 0;
      healthBonus = (shopData['health'] as num?)?.toDouble() ?? 0;
      manaBonus = (shopData['mana'] as num?)?.toDouble() ?? 0;
    }

    // 根据装备名称设置图标和颜色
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

    // 生成基于属性的描述
    String attributeDescription = '';
    List<String> attributes = [];

    if (attackBonus > 0) {
      attributes.add('攻击力 +${attackBonus.toInt()}');
    }
    if (defenseBonus > 0) {
      attributes.add('防御力 +${defenseBonus.toInt()}');
    }
    if (healthBonus > 0) {
      attributes.add('生命值 +${healthBonus.toInt()}');
    }
    if (manaBonus > 0) {
      attributes.add('法力值 +${manaBonus.toInt()}');
    }

    attributeDescription = attributes.isNotEmpty ? attributes.join(', ') : '无特殊属性';

    return EquipmentItem(
      name,
      attributeDescription, // 使用属性描述替代原描述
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

  // 从商店物品创建装备项（保留旧方法以兼容性）
  factory EquipmentItem.fromShopItem(String name, String description, int id) {
    return EquipmentItem.fromShopData(name, description, id, null);
  }

  // 转换为JSON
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
    };
  }

  // 从JSON创建
  factory EquipmentItem.fromJson(Map<String, dynamic> json) {
    // 添加调试日志
    final attackBonus = json['attackBonus']?.toDouble() ?? 0;
    final defenseBonus = json['defenseBonus']?.toDouble() ?? 0;
    final healthBonus = json['healthBonus']?.toDouble() ?? 0;
    final manaBonus = json['manaBonus']?.toDouble() ?? 0;

    // 检查异常值
    if (attackBonus > 10000 || defenseBonus > 10000 || healthBonus > 100000 || manaBonus > 100000) {
      debugPrint('⚠️ 装备数据异常: ${json['name']} - 攻击:$attackBonus, 防御:$defenseBonus, 生命:$healthBonus, 法力:$manaBonus');
    }

    IconData? icon;
    if (json['iconCodePoint'] != null) {
      icon = IconData(json['iconCodePoint'], fontFamily: 'MaterialIcons');
    }

    // 如果没有 iconPath，尝试从 GameIcons 获取
    String? iconPath = json['iconPath'];
    if (iconPath == null && json['name'] != null) {
      iconPath = GameIcons.getIconPath(json['name']);
    }

    // 获取品质
    EquipmentQuality? quality;
    if (json['quality'] != null) {
      quality = EquipmentQuality.values[json['quality']];
    }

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
    );
  }
}
