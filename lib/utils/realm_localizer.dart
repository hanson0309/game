import '../l10n/app_localizations.dart';

/// Realm name localization utility
class RealmLocalizer {
  /// Get localized version of a realm name
  static String getRealmName(AppLocalizations l10n, String realmName) {
    switch (realmName) {
      case 'Mortal':
        return l10n.realm_mortal;
      case 'Qi Refining':
        return l10n.realm_qi_refining;
      case 'Foundation Establishment':
        return l10n.realm_foundation;
      case 'Golden Core':
        return l10n.realm_golden_core;
      case 'Nascent Soul':
        return l10n.realm_nascent_soul;
      case 'Soul Formation':
        return l10n.realm_soul_formation;
      case 'Void Refinement':
        return l10n.realm_void_refinement;
      case 'Body Integration':
        return l10n.realm_body_integration;
      case 'Mahayana':
        return l10n.realm_mahayana;
      case 'Tribulation Transcendence':
        return l10n.realm_tribulation;
      case 'Ascension':
        return l10n.realm_ascension;
      case 'True Immortal':
        return l10n.realm_true_immortal;
      case 'Mystic Immortal':
        return l10n.realm_mystic_immortal;
      case 'Golden Immortal':
        return l10n.realm_golden_immortal;
      case 'Taiyi True Immortal':
        return l10n.realm_taiyi_true_immortal;
      case 'Daluo Golden Immortal':
        return l10n.realm_daluo_golden_immortal;
      case 'Divine Monarch':
        return l10n.realm_divine_monarch;
      case 'True God':
        return l10n.realm_true_god;
      case 'Sovereign God':
        return l10n.realm_sovereign_god;
      case 'Supreme God':
        return l10n.realm_supreme_god;
      case 'Primordial Dao Ancestor':
        return l10n.realm_primordial_dao_ancestor;
      case 'Primeval Saint Sovereign':
        return l10n.realm_primeval_saint_sovereign;
      case 'Infinite Celestial Sovereign':
        return l10n.realm_infinite_celestial_sovereign;
      case 'Eternal Sovereign':
        return l10n.realm_eternal_sovereign;
      default:
        return realmName; // Return original name if no translation found
    }
  }

  /// Get localized version of a realm stage
  static String getRealmStage(AppLocalizations l10n, String stage) {
    switch (stage) {
      case 'Mortal':
        return l10n.realm_stage_mortal;
      case 'Cultivator':
        return l10n.realm_stage_cultivator;
      case 'Immortal':
        return l10n.realm_stage_immortal;
      case 'Deity':
        return l10n.realm_stage_deity;
      default:
        return stage;
    }
  }

  /// Get localized version of a layer suffix
  static String getLayerSuffix(AppLocalizations l10n, String suffix) {
    switch (suffix) {
      case '初期':
        return l10n.realm_layer_early;
      case '中期':
        return l10n.realm_layer_middle;
      case '后期':
        return l10n.realm_layer_late;
      case '层':
        return l10n.realm_layer_layer;
      case '重天':
        return l10n.realm_layer_heaven;
      default:
        return suffix;
    }
  }

  /// Convert number to Chinese or English ordinal text
  static String numberToText(AppLocalizations l10n, int num, bool isChinese) {
    if (isChinese) {
      const chinese = ['', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
      if (num <= 10) return chinese[num];
      if (num < 20) return '十${chinese[num - 10]}';
      if (num == 20) return '二十';
      return '${chinese[num ~/ 10]}十${num % 10 == 0 ? '' : chinese[num % 10]}';
    } else {
      // English ordinals
      if (num == 1) return '1st';
      if (num == 2) return '2nd';
      if (num == 3) return '3rd';
      return '${num}th';
    }
  }
}
