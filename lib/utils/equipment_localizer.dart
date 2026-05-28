import '../l10n/app_localizations.dart';
import '../models/equipment_item.dart';
import 'item_localizer.dart';

/// Helper class for localizing equipment-related text
class EquipmentLocalizer {
  /// Get localized quality name
  static String getQualityName(AppLocalizations l10n, EquipmentQuality quality) {
    switch (quality) {
      case EquipmentQuality.common:
        return l10n.equipment_quality_common;
      case EquipmentQuality.uncommon:
        return l10n.equipment_quality_uncommon;
      case EquipmentQuality.rare:
        return l10n.equipment_quality_rare;
      case EquipmentQuality.epic:
        return l10n.equipment_quality_epic;
      case EquipmentQuality.legendary:
        return l10n.equipment_quality_legendary;
    }
  }

  /// Get localized type name
  static String getTypeName(AppLocalizations l10n, EquipmentType type) {
    switch (type) {
      case EquipmentType.weapon:
        return l10n.equipment_type_weapon;
      case EquipmentType.armor:
        return l10n.equipment_type_armor;
      case EquipmentType.shoes:
        return l10n.equipment_type_shoes;
      case EquipmentType.hat:
        return l10n.equipment_type_hat;
      case EquipmentType.gloves:
        return l10n.equipment_type_gloves;
      case EquipmentType.accessory:
        return l10n.equipment_type_accessory;
    }
  }

  /// Get localized display name with quality prefix
  static String getDisplayName(AppLocalizations l10n, EquipmentItem item) {
    final qualityName = getQualityName(l10n, item.quality);
    // Use ItemLocalizer to get the localized equipment name
    // Pass the item's name (which could be Chinese or English) to get the localized version
    final localizedName = ItemLocalizer.getEquipmentName(l10n, item.name);
    return '[$qualityName] $localizedName';
  }
}
