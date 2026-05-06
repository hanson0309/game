import '../l10n/app_localizations.dart';

/// Helper class for localizing technique-related text
class TechniqueLocalizer {
  /// Get localized technique name by ID
  static String getTechniqueName(AppLocalizations l10n, String techniqueId) {
    switch (techniqueId) {
      case 'basic_cultivation':
        return l10n.technique_basic_breathing;
      case 'qi_gathering':
        return l10n.technique_qi_gathering;
      case 'spirit_strike':
        return l10n.technique_spirit_impact;
      case 'flame_burst':
        return l10n.technique_flame_burst;
      case 'meditation':
        return l10n.technique_meditation;
      default:
        return techniqueId; // Fallback to ID if not found
    }
  }

  /// Get localized technique description by ID
  static String getTechniqueDescription(AppLocalizations l10n, String techniqueId) {
    switch (techniqueId) {
      case 'basic_cultivation':
        return l10n.technique_basic_breathing_desc;
      case 'qi_gathering':
        return l10n.technique_qi_gathering_desc;
      case 'spirit_strike':
        return l10n.technique_spirit_impact_desc;
      case 'flame_burst':
        return l10n.technique_flame_burst_desc;
      case 'meditation':
        return l10n.technique_meditation_desc;
      default:
        return '';
    }
  }
}
