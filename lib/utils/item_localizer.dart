import '../l10n/app_localizations.dart';

/// Item name localization utility class (equipment, materials, consumables, etc.)
class ItemLocalizer {
  /// Get localized material name
  static String getMaterialName(AppLocalizations l10n, String materialId) {
    switch (materialId) {
      // Beast materials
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

      // Demon materials
      case 'magic_crystal':
        return l10n.material_magic_crystal;
      case 'magic_essence':
        return l10n.material_magic_essence;
      case 'demon_horn':
        return l10n.material_demon_horn;

      // Ore materials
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

      // Spirit materials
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

      // Herb materials
      case 'spirit_herb':
        return l10n.material_spirit_herb;
      case 'ginseng':
        return l10n.material_ginseng;
      case 'lingzhi':
        return l10n.material_lingzhi;

      default:
        return materialId; // Return ID if no translation available
    }
  }

  /// Get localized equipment name
  static String getEquipmentName(AppLocalizations l10n, String equipmentId) {
    switch (equipmentId) {
      // Weapons
      case 'wooden_sword':
        return l10n.equipment_wooden_sword;
      case 'iron_sword':
        return l10n.equipment_iron_sword;
      case 'steel_sword':
        return l10n.equipment_steel_sword;
      case 'spirit_sword':
        return l10n.equipment_spirit_sword;

      // Armor
      case 'cloth_armor':
        return l10n.equipment_cloth_armor;
      case 'leather_armor':
        return l10n.equipment_leather_armor;
      case 'iron_armor':
        return l10n.equipment_iron_armor;
      case 'steel_armor':
        return l10n.equipment_steel_armor;
      case 'bronze_armor':
        return l10n.equipment_bronze_armor;

      // Boots
      case 'combat_boots':
        return l10n.equipment_combat_boots;

      // Accessories
      case 'jade_pendant':
        return l10n.equipment_jade_pendant;
      case 'spirit_ring':
        return l10n.equipment_spirit_ring;
      case 'elemental_talisman':
      case 'elemental_amulet':
        return l10n.equipment_elemental_talisman;

      default:
        return equipmentId;
    }
  }

  /// Get localized equipment description
  static String getEquipmentDescription(AppLocalizations l10n, String equipmentId) {
    switch (equipmentId) {
      case 'wooden_sword':
        return l10n.equipment_wooden_sword_desc;
      case 'iron_sword':
        return l10n.equipment_iron_sword_desc;
      case 'steel_sword':
        return l10n.equipment_steel_sword_desc;
      case 'cloth_armor':
        return l10n.equipment_cloth_armor_desc;
      case 'leather_armor':
        return l10n.equipment_leather_armor_desc;
      case 'steel_armor':
        return l10n.equipment_steel_armor_desc;
      case 'spirit_sword':
        return l10n.equipment_spirit_sword_desc;
      case 'jade_pendant':
        return l10n.equipment_jade_pendant_desc;
      case 'spirit_ring':
        return l10n.equipment_spirit_ring_desc;
      default:
        return '';
    }
  }

  /// Get localized consumable name
  static String getConsumableName(AppLocalizations l10n, String itemName) {
    switch (itemName) {
      case 'Healing Pill':
        return l10n.item_healing_pill;
      case 'Mana Pill':
      case 'Spirit Restoration Pill':
        return l10n.item_mana_pill;
      case 'Experience Pill':
        return l10n.item_exp_pill;
      case 'Spirit Stone':
        return l10n.item_spirit_stone;
      case 'Basic Cultivation Manual':
        return l10n.item_basic_manual;
      default:
        return itemName;
    }
  }
}
