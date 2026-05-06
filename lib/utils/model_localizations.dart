import '../models/player.dart';
import '../models/cultivation_realm.dart';
import '../models/material_item.dart';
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
