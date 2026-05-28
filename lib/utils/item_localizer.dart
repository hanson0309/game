import '../l10n/app_localizations.dart';

/// 物品名称本地化工具类（装备、材料、消耗品等）
class ItemLocalizer {
  /// 获取材料名称的本地化版本
  static String getMaterialName(AppLocalizations l10n, String materialId) {
    switch (materialId) {
      // 妖兽类
      case 'beast_hide':
        return l10n.material_beast_hide;
      case 'beast_bone':
        return l10n.material_beast_bone;
      case 'beast_fang':
        return l10n.material_beast_fang;
      case 'beast_blood':
        return l10n.material_beast_blood;
      case 'beast_core':
        return l10n.material_beast_core;

      // 魔族类
      case 'magic_crystal':
        return l10n.material_magic_crystal;
      case 'magic_essence':
        return l10n.material_magic_essence;
      case 'demon_horn':
        return l10n.material_demon_horn;

      // 矿石类
      case 'iron_ore':
        return l10n.material_iron_ore;
      case 'copper_ore':
        return l10n.material_copper_ore;
      case 'silver_ore':
        return l10n.material_silver_ore;
      case 'gold_ore':
        return l10n.material_gold_ore;
      case 'mithril_ore':
        return l10n.material_mithril_ore;
      case 'adamantite_ore':
        return l10n.material_adamantite_ore;

      // 灵材类
      case 'spirit_wood':
        return l10n.material_spirit_wood;
      case 'spirit_stone_fragment':
        return l10n.material_spirit_stone_fragment;
      case 'jade_essence':
        return l10n.material_jade_essence;
      case 'phoenix_feather':
        return l10n.material_phoenix_feather;
      case 'dragon_scale':
        return l10n.material_dragon_scale;

      // 草药类
      case 'spirit_herb':
        return l10n.material_spirit_herb;
      case 'ginseng':
        return l10n.material_ginseng;
      case 'lingzhi':
        return l10n.material_lingzhi;

      default:
        return materialId; // 如果没有翻译，返回ID
    }
  }

  /// 获取装备名称的本地化版本
  static String getEquipmentName(AppLocalizations l10n, String equipmentId) {
    switch (equipmentId) {
      // 武器
      case 'wooden_sword':
      case '木剑':
        return l10n.equipment_wooden_sword;
      case 'iron_sword':
      case '铁剑':
        return l10n.equipment_iron_sword;
      case 'steel_sword':
      case '钢剑':
        return l10n.equipment_steel_sword;
      case 'spirit_sword':
      case '灵剑':
        return l10n.equipment_spirit_sword;

      // 护甲
      case 'cloth_armor':
      case '布甲':
        return l10n.equipment_cloth_armor;
      case 'leather_armor':
      case '皮甲':
        return l10n.equipment_leather_armor;
      case 'iron_armor':
      case '铁甲':
        return l10n.equipment_iron_armor;
      case 'steel_armor':
      case '钢甲':
        return l10n.equipment_steel_armor;
      case 'bronze_armor':
      case '青铜甲':
        return l10n.equipment_bronze_armor;

      // 鞋子
      case 'combat_boots':
      case '战靴':
        return l10n.equipment_combat_boots;

      // 饰品
      case 'jade_pendant':
      case '玉佩':
        return l10n.equipment_jade_pendant;
      case 'spirit_ring':
      case '灵戒':
        return l10n.equipment_spirit_ring;
      case 'elemental_talisman':
      case 'elemental_amulet':
      case '元素护符':
        return l10n.equipment_elemental_talisman;

      default:
        return equipmentId;
    }
  }

  /// 获取装备描述的本地化版本
  static String getEquipmentDescription(AppLocalizations l10n, String equipmentId) {
    switch (equipmentId) {
      case 'wooden_sword':
      case '木剑':
        return l10n.equipment_wooden_sword_desc;
      case 'iron_sword':
      case '铁剑':
        return l10n.equipment_iron_sword_desc;
      case 'steel_sword':
      case '钢剑':
        return l10n.equipment_steel_sword_desc;
      case 'cloth_armor':
      case '布甲':
        return l10n.equipment_cloth_armor_desc;
      case 'leather_armor':
      case '皮甲':
        return l10n.equipment_leather_armor_desc;
      case 'steel_armor':
      case '钢甲':
        return l10n.equipment_steel_armor_desc;
      case 'spirit_sword':
      case '灵剑':
        return l10n.equipment_spirit_sword_desc;
      case 'jade_pendant':
      case '玉佩':
        return l10n.equipment_jade_pendant_desc;
      case 'spirit_ring':
      case '灵戒':
        return l10n.equipment_spirit_ring_desc;
      default:
        return '';
    }
  }

  /// 获取消耗品名称的本地化版本
  static String getConsumableName(AppLocalizations l10n, String itemName) {
    switch (itemName) {
      case '疗伤丹':
        return l10n.item_healing_pill;
      case '回灵丹':
        return l10n.item_mana_pill;
      case '经验丹':
        return l10n.item_exp_pill;
      case '灵石':
        return l10n.item_spirit_stone;
      case '基础修炼手册':
        return l10n.item_basic_manual;
      default:
        return itemName;
    }
  }
}
