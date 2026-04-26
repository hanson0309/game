// 游戏图标资源映射
class GameIcons {
  // 装备图标映射
  static const Map<String, String> equipment = {
    // 武器
    '木剑': 'assets/equipment/weapons/wooden_sword.png',
    '铁剑': 'assets/equipment/weapons/Iron_sword.png',
    '钢刀': 'assets/equipment/weapons/knife.png',
    '法杖': 'assets/equipment/weapons/staff.png',

    // 手套/护手
    '布手套': 'assets/equipment/weapons/cloth_gloves.png',
    '铁制护手': 'assets/equipment/weapons/Iron_gloves.png',
    '护腕': 'assets/equipment/armor/shoes_hand_protector.png',

    // 防具/铠甲
    '布甲': 'assets/equipment/weapons/cloth_armor.png',
    '皮甲': 'assets/equipment/weapons/leather_armor.png',
    '钢甲': 'assets/equipment/weapons/iron_armor.png',

    // 头盔/帽子
    '布帽': 'assets/equipment/weapons/shield_magic_hat.png',
    '铁盔': 'assets/equipment/weapons/shield_magic_hat.png',

    // 鞋子/靴子
    '布靴': 'assets/equipment/weapons/cloth_shoes.png',
    '疾风靴': 'assets/equipment/weapons/switf_boots.png',

    // 饰品
    '青铜戒指': 'assets/equipment/weapons/bronze_ring.png',
    '灵力戒指': 'assets/equipment/weapons/spirit_ring.png',
    '玉石项链': 'assets/equipment/weapons/jade_necklace.png',
    '皮革腰带': 'assets/equipment/weapons/leather_belt.png',

    // 特殊物品
    '力量符文': 'assets/equipment/weapons/power_gem.png',
    '红宝石': 'assets/equipment/weapons/ruby.png',
    '蓝宝石': 'assets/equipment/weapons/sapphire.png',
  };

  // 消耗品图标映射
  static const Map<String, String> consumables = {
    '疗伤丹': 'assets/items/consumables/life_potion.png',
    '回灵丹': 'assets/items/consumables/mana_potion.png',
    '经验丹': 'assets/items/consumables/advanced_potion.png',
    '造气丹': 'assets/items/consumables/qi_generating_pill.png',
  };

  // 材料图标映射
  static const Map<String, String> materials = {
    '灵草': 'assets/items/materials/spirit_herbs.png',
    '钢材': 'assets/items/materials/steel.png',
    '铁矿': 'assets/items/materials/iron_ore.png',
    '蓝晶': 'assets/items/materials/aquamarine.png',
    '魔晶': 'assets/items/materials/magic_crystal.png',
    '血莲': 'assets/items/materials/blood_lotus.png',
    '灵芝': 'assets/items/materials/ganoderma_lucidum.png',
    '灵石': 'assets/items/materials/spirit_stone.png',
  };

  // 功法/技能图标映射
  static const Map<String, String> techniques = {
    '基础吐纳术': 'assets/skills/basic_cultivation.png',
    '聚气诀': 'assets/skills/qi_gathering.png',
    '灵力冲击': 'assets/skills/spirit_strike.png',
    '烈焰爆发': 'assets/skills/flame_burst.png',
    '冥想术': 'assets/skills/meditation.png',
    '金刚不坏身': 'assets/skills/iron_body.png',
  };

  // 属性图标映射
  static const Map<String, String> attributes = {
    'attack': 'assets/attributes/attack.png',
    'defense': 'assets/attributes/defense.png',
    'health': 'assets/attributes/health.png',
    'mana': 'assets/attributes/bana.png',
  };

  // 根据物品名称获取图标路径
  static String? getIconPath(String itemName) {
    // 优先查找装备
    if (equipment.containsKey(itemName)) {
      return equipment[itemName];
    }

    // 查找消耗品
    if (consumables.containsKey(itemName)) {
      return consumables[itemName];
    }

    // 查找材料
    if (materials.containsKey(itemName)) {
      return materials[itemName];
    }

    // 查找功法
    if (techniques.containsKey(itemName)) {
      return techniques[itemName];
    }

    return null;
  }

  // 根据属性类型获取图标路径
  static String? getAttributeIcon(String attributeType) {
    return attributes[attributeType];
  }
}
