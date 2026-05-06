import '../l10n/app_localizations.dart';

/// 境界名称本地化工具类
class RealmLocalizer {
  /// 获取境界名称的本地化版本
  static String getRealmName(AppLocalizations l10n, String realmName) {
    switch (realmName) {
      case '凡人':
        return l10n.realm_mortal;
      case '练气期':
        return l10n.realm_qi_refining;
      case '筑基期':
        return l10n.realm_foundation;
      case '金丹期':
        return l10n.realm_golden_core;
      case '元婴期':
        return l10n.realm_nascent_soul;
      case '化神期':
        return l10n.realm_spirit_transformation;
      case '炼虚期':
        return l10n.realm_void_refinement;
      case '合体期':
        return l10n.realm_unity;
      case '大乘期':
        return l10n.realm_mahayana;
      case '渡劫期':
        return l10n.realm_tribulation;
      case '地仙':
        return l10n.realm_earth_immortal;
      case '天仙':
        return l10n.realm_heaven_immortal;
      case '玄仙':
        return l10n.realm_mystic_immortal;
      case '金仙':
        return l10n.realm_golden_immortal;
      case '太乙金仙':
        return l10n.realm_taiyi_golden_immortal;
      case '大罗金仙':
        return l10n.realm_daluo_golden_immortal;
      case '准圣':
        return l10n.realm_quasi_sage;
      case '混元大罗金仙':
        return l10n.realm_hunyuan_daluo;
      case '圣人':
        return l10n.realm_sage;
      case '天道圣人':
        return l10n.realm_heavenly_dao_sage;
      case '大道圣人':
        return l10n.realm_great_dao_sage;
      case '混沌主宰':
        return l10n.realm_chaos_sovereign;
      case '永恒至尊':
        return l10n.realm_eternal_supreme;
      case '无上天尊':
        return l10n.realm_supreme_celestial;
      default:
        return realmName; // 如果没有翻译，返回原名
    }
  }

  /// 获取境界阶段的本地化版本
  static String getRealmStage(AppLocalizations l10n, String stage) {
    switch (stage) {
      case '凡人':
        return l10n.realm_stage_mortal;
      case '修士':
        return l10n.realm_stage_cultivator;
      case '仙人':
        return l10n.realm_stage_immortal;
      case '神灵':
        return l10n.realm_stage_deity;
      default:
        return stage;
    }
  }

  /// 获取层数后缀的本地化版本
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

  /// 数字转中文或英文
  static String numberToText(AppLocalizations l10n, int num, bool isChinese) {
    if (isChinese) {
      const chinese = ['', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
      if (num <= 10) return chinese[num];
      if (num < 20) return '十${chinese[num - 10]}';
      if (num == 20) return '二十';
      return '${chinese[num ~/ 10]}十${num % 10 == 0 ? '' : chinese[num % 10]}';
    } else {
      // 英文序数词
      if (num == 1) return '1st';
      if (num == 2) return '2nd';
      if (num == 3) return '3rd';
      return '${num}th';
    }
  }
}
