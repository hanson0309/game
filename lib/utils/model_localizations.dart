import 'package:flutter/foundation.dart';
import '../models/player.dart';
import '../models/cultivation_realm.dart';
import '../models/material_item.dart';
import '../models/enemy.dart';
import '../models/achievement.dart';
import '../models/technique.dart';
import '../models/skill.dart';
import '../l10n/app_localizations.dart';
import 'realm_localizer.dart';
import 'item_localizer.dart';

/// Player模型的本地化扩展
extension PlayerLocalization on Player {
  /// 获取本地化的完整境界名称（包含层数）
  String getLocalizedFullRealmName(AppLocalizations l10n) {
    final realmName = RealmLocalizer.getRealmName(l10n, currentRealm.name);

    // 如果只有1层，直接返回境界名
    if (currentRealm.layers == 1) return realmName;

    // 3层境界用初期/中期/后期
    if (currentRealm.layers == 3) {
      if (currentLayer == 1) return '$realmName ${RealmLocalizer.getLayerSuffix(l10n, '初期')}';
      if (currentLayer == 2) return '$realmName ${RealmLocalizer.getLayerSuffix(l10n, '中期')}';
      return '$realmName ${RealmLocalizer.getLayerSuffix(l10n, '后期')}';
    }

    // 判断是否是中文环境
    final isChinese = l10n.localeName == 'zh';

    // 5层以上用"X层"或"X重天"
    if (level >= 10) {
      // 仙人阶段用"重天"
      final numberText = RealmLocalizer.numberToText(l10n, currentLayer, isChinese);
      final suffix = RealmLocalizer.getLayerSuffix(l10n, '重天');
      return isChinese ? '$realmName$numberText$suffix' : '$realmName $numberText $suffix';
    } else if (currentRealm.layers >= 6) {
      // 修士阶段用"X层"
      final numberText = RealmLocalizer.numberToText(l10n, currentLayer, isChinese);
      final suffix = RealmLocalizer.getLayerSuffix(l10n, '层');
      return isChinese ? '$realmName$numberText$suffix' : '$realmName $numberText $suffix';
    } else {
      // 其他用"X层"
      final numberText = RealmLocalizer.numberToText(l10n, currentLayer, isChinese);
      final suffix = RealmLocalizer.getLayerSuffix(l10n, '层');
      return isChinese ? '$realmName$numberText$suffix' : '$realmName $numberText $suffix';
    }
  }
}

/// CultivationRealm模型的本地化扩展
extension CultivationRealmLocalization on CultivationRealm {
  /// 获取本地化的境界名称
  String getLocalizedName(AppLocalizations l10n) {
    return RealmLocalizer.getRealmName(l10n, name);
  }

  /// 获取本地化的境界阶段
  String getLocalizedStage(AppLocalizations l10n) {
    return RealmLocalizer.getRealmStage(l10n, stage);
  }
}

/// MaterialItem模型的本地化扩展
extension MaterialItemLocalization on MaterialItem {
  /// 获取本地化的材料名称
  String getLocalizedName(AppLocalizations l10n) {
    return ItemLocalizer.getMaterialName(l10n, id);
  }
}

/// Enemy模型的本地化扩展
extension EnemyLocalization on Enemy {
  /// 获取本地化的敌人名称
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit;
      case 'forest_wolf': return l10n.enemy_forest_wolf;
      case 'shadow_cat': return l10n.enemy_shadow_cat;
      case 'swamp_crocodile': return l10n.enemy_swamp_crocodile;
      case 'iron_golem': return l10n.enemy_iron_golem;
      case 'fire_spirit': return l10n.enemy_fire_spirit;
      case 'rogue_cultivator': return l10n.enemy_rogue_cultivator;
      case 'ancient_dragon': return l10n.enemy_ancient_dragon;
      case 'demon_lord': return l10n.enemy_demon_lord;
      default:
        debugPrint('⚠️ Missing translation for enemy: $id');
        return id;
    }
  }

  /// 获取本地化的敌人描述
  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit_desc;
      case 'forest_wolf': return l10n.enemy_forest_wolf_desc;
      case 'shadow_cat': return l10n.enemy_shadow_cat_desc;
      case 'swamp_crocodile': return l10n.enemy_swamp_crocodile_desc;
      case 'iron_golem': return l10n.enemy_iron_golem_desc;
      case 'fire_spirit': return l10n.enemy_fire_spirit_desc;
      case 'rogue_cultivator': return l10n.enemy_rogue_cultivator_desc;
      case 'ancient_dragon': return l10n.enemy_ancient_dragon_desc;
      case 'demon_lord': return l10n.enemy_demon_lord_desc;
      default: return '';
    }
  }

  /// 获取本地化的敌人类型名称
  String getTypeName(AppLocalizations l10n) {
    switch (type) {
      case EnemyType.beast: return l10n.enemy_type_beast;
      case EnemyType.demon: return l10n.enemy_type_demon;
      case EnemyType.cultivator: return l10n.enemy_type_cultivator;
      case EnemyType.spirit: return l10n.enemy_type_spirit;
    }
  }
}

/// Achievement模型的本地化扩展
extension AchievementLocalization on Achievement {
  /// 获取本地化的成就名称
  String getName(AppLocalizations l10n) {
    switch (id) {
      // Cultivation breakthroughs (7)
      case 'first_breakthrough': return l10n.achievement_first_breakthrough;
      case 'foundation_builder': return l10n.achievement_foundation_builder;
      case 'golden_core': return l10n.achievement_golden_core;
      case 'nascent_soul': return l10n.achievement_nascent_soul;
      case 'spirit_transformation': return l10n.achievement_spirit_transformation;
      case 'void_refinement': return l10n.achievement_void_refinement;
      case 'immortal_ascension': return l10n.achievement_immortal_ascension;

      // Layer milestones (3)
      case 'layer_10': return l10n.achievement_layer_10;
      case 'total_layers_50': return l10n.achievement_total_layers_50;
      case 'total_layers_100': return l10n.achievement_total_layers_100;

      // Cultivation count (3)
      case 'cultivate_100': return l10n.achievement_cultivate_100;
      case 'cultivate_1000': return l10n.achievement_cultivate_1000;
      case 'cultivate_10000': return l10n.achievement_cultivate_10000;

      // Technique achievements (3)
      case 'first_technique': return l10n.achievement_first_technique;
      case 'technique_collector': return l10n.achievement_technique_collector;
      case 'technique_master': return l10n.achievement_technique_master;

      // Equipment achievements (3)
      case 'first_equipment': return l10n.achievement_first_equipment;
      case 'equipment_collector': return l10n.achievement_equipment_collector;
      case 'equipment_hoarder': return l10n.achievement_equipment_hoarder;

      // Spirit stones (3)
      case 'spirit_stones_1000': return l10n.achievement_spirit_stones_1000;
      case 'spirit_stones_10000': return l10n.achievement_spirit_stones_10000;
      case 'spirit_stones_100000': return l10n.achievement_spirit_stones_100000;

      // Shop purchases (2)
      case 'shop_purchase_10': return l10n.achievement_shop_purchase_10;
      case 'shop_purchase_100': return l10n.achievement_shop_purchase_100;

      // Item usage (2)
      case 'item_user_50': return l10n.achievement_item_user_50;
      case 'item_user_500': return l10n.achievement_item_user_500;

      default:
        debugPrint('⚠️ Missing translation for achievement: $id');
        return id;
    }
  }

  /// 获取本地化的成就描述
  String getDescription(AppLocalizations l10n) {
    switch (id) {
      // Cultivation breakthroughs (7)
      case 'first_breakthrough': return l10n.achievement_first_breakthrough_desc;
      case 'foundation_builder': return l10n.achievement_foundation_builder_desc;
      case 'golden_core': return l10n.achievement_golden_core_desc;
      case 'nascent_soul': return l10n.achievement_nascent_soul_desc;
      case 'spirit_transformation': return l10n.achievement_spirit_transformation_desc;
      case 'void_refinement': return l10n.achievement_void_refinement_desc;
      case 'immortal_ascension': return l10n.achievement_immortal_ascension_desc;

      // Layer milestones (3)
      case 'layer_10': return l10n.achievement_layer_10_desc;
      case 'total_layers_50': return l10n.achievement_total_layers_50_desc;
      case 'total_layers_100': return l10n.achievement_total_layers_100_desc;

      // Cultivation count (3)
      case 'cultivate_100': return l10n.achievement_cultivate_100_desc;
      case 'cultivate_1000': return l10n.achievement_cultivate_1000_desc;
      case 'cultivate_10000': return l10n.achievement_cultivate_10000_desc;

      // Technique achievements (3)
      case 'first_technique': return l10n.achievement_first_technique_desc;
      case 'technique_collector': return l10n.achievement_technique_collector_desc;
      case 'technique_master': return l10n.achievement_technique_master_desc;

      // Equipment achievements (3)
      case 'first_equipment': return l10n.achievement_first_equipment_desc;
      case 'equipment_collector': return l10n.achievement_equipment_collector_desc;
      case 'equipment_hoarder': return l10n.achievement_equipment_hoarder_desc;

      // Spirit stones (3)
      case 'spirit_stones_1000': return l10n.achievement_spirit_stones_1000_desc;
      case 'spirit_stones_10000': return l10n.achievement_spirit_stones_10000_desc;
      case 'spirit_stones_100000': return l10n.achievement_spirit_stones_100000_desc;

      // Shop purchases (2)
      case 'shop_purchase_10': return l10n.achievement_shop_purchase_10_desc;
      case 'shop_purchase_100': return l10n.achievement_shop_purchase_100_desc;

      // Item usage (2)
      case 'item_user_50': return l10n.achievement_item_user_50_desc;
      case 'item_user_500': return l10n.achievement_item_user_500_desc;

      default: return '';
    }
  }
}

/// Technique模型的本地化扩展
extension TechniqueLocalization on Technique {
  /// 获取本地化的功法名称
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'basic_cultivation': return l10n.technique_basic_cultivation;
      case 'qi_gathering': return l10n.technique_qi_gathering;
      case 'spirit_strike': return l10n.technique_spirit_strike;
      case 'flame_burst': return l10n.technique_flame_burst;
      case 'meditation': return l10n.technique_meditation;
      case 'iron_body': return l10n.technique_iron_body;
      default:
        debugPrint('⚠️ Missing translation for technique: $id');
        return id;
    }
  }

  /// 获取本地化的功法描述
  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'basic_cultivation': return l10n.technique_basic_cultivation_desc;
      case 'qi_gathering': return l10n.technique_qi_gathering_desc;
      case 'spirit_strike': return l10n.technique_spirit_strike_desc;
      case 'flame_burst': return l10n.technique_flame_burst_desc;
      case 'meditation': return l10n.technique_meditation_desc;
      case 'iron_body': return l10n.technique_iron_body_desc;
      default: return '';
    }
  }
}

/// Skill模型的本地化扩展
extension SkillLocalization on Skill {
  /// 获取本地化的技能名称
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'thunder_breath': return l10n.skill_thunder_breath;
      case 'spirit_strike': return l10n.skill_spirit_strike;
      case 'flame_burst': return l10n.skill_flame_burst;
      case 'meditation': return l10n.skill_meditation;
      case 'iron_body': return l10n.skill_iron_body;
      default:
        debugPrint('⚠️ Missing translation for skill: $id');
        return id;
    }
  }

  /// 获取本地化的技能描述
  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'thunder_breath': return l10n.skill_thunder_breath_desc;
      case 'spirit_strike': return l10n.skill_spirit_strike_desc;
      case 'flame_burst': return l10n.skill_flame_burst_desc;
      case 'meditation': return l10n.skill_meditation_desc;
      case 'iron_body': return l10n.skill_iron_body_desc;
      default: return '';
    }
  }
}
