import 'package:flutter/foundation.dart';
import '../models/player.dart';
import '../models/cultivation_realm.dart';
import '../models/material_item.dart';
import '../models/enemy.dart';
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
