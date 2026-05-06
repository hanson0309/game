# Internationalization (i18n) Guide

## Overview

This document describes the internationalization system implemented in the Immortal Cultivation Game. The app uses Flutter's official `flutter_localizations` package and ARB (Application Resource Bundle) files for managing translations.

## Supported Languages

The game currently supports two languages:

- **Chinese (Simplified)** - `zh_CN` (Default)
- **English** - `en`

The default language is Chinese (Simplified), which will be used when the app first launches or if the system locale is not supported.

## Architecture

### Key Components

1. **ARB Files** (`lib/l10n/`)
   - `app_zh.arb` - Chinese translations
   - `app_en.arb` - English translations

2. **LocaleProvider** (`lib/providers/locale_provider.dart`)
   - Manages current locale state
   - Persists language preference to SharedPreferences
   - Notifies listeners when locale changes

3. **Generated Files** (`.dart_tool/flutter_gen/gen_l10n/`)
   - `app_localizations.dart` - Main localization class
   - `app_localizations_zh.dart` - Chinese implementation
   - `app_localizations_en.dart` - English implementation

4. **Configuration**
   - `l10n.yaml` - Localization generation settings
   - `pubspec.yaml` - Dependencies and generation flags

### How It Works

1. User selects a language in Settings
2. LocaleProvider updates the locale and saves to SharedPreferences
3. MaterialApp rebuilds with new locale
4. All Text widgets using AppLocalizations automatically update

## Adding New Translations

### Step 1: Add Translation Keys to ARB Files

Add your translation key to both `app_zh.arb` and `app_en.arb`:

**app_zh.arb:**
```json
{
  "myNewKey": "我的新文本",
  "@myNewKey": {
    "description": "Description of what this text is for"
  }
}
```

**app_en.arb:**
```json
{
  "myNewKey": "My New Text",
  "@myNewKey": {
    "description": "Description of what this text is for"
  }
}
```

### Step 2: Regenerate Localization Files

Run the following command to regenerate the localization classes:

```bash
flutter gen-l10n
```

This will update the generated files in `.dart_tool/flutter_gen/gen_l10n/`.

### Step 3: Use in Your Code

Import and use the translation in your widget:

```dart
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// In your widget build method:
Text(AppLocalizations.of(context)!.myNewKey)
```

## Translation Key Naming Convention

Follow these naming conventions for consistency:

### Pattern: `{screen}_{section}_{element}`

Examples:
- `settings_title` - Settings screen title
- `settings_audio_music` - Music toggle in audio section
- `settings_game_logout` - Logout button in game section
- `dialog_logout_title` - Logout dialog title
- `common_confirm` - Common confirm button

### Categories:

1. **Screen-specific keys**: `{screen}_{section}_{element}`
   - `settings_audio_title`
   - `settings_language_current`

2. **Dialog keys**: `dialog_{name}_{element}`
   - `dialog_logout_title`
   - `dialog_reset_message`

3. **Common keys**: `common_{element}`
   - `common_confirm`
   - `common_cancel`
   - `common_loading`

4. **Notification keys**: `notification_{type}`
   - `notification_reset_success`
   - `notification_coming_soon`

## Translations with Variables

For translations that need dynamic values, use placeholders:

**app_zh.arb:**
```json
{
  "notification_coming_soon": "{feature} 功能即将推出",
  "@notification_coming_soon": {
    "description": "Coming soon notification",
    "placeholders": {
      "feature": {
        "type": "String",
        "example": "导出存档"
      }
    }
  }
}
```

**app_en.arb:**
```json
{
  "notification_coming_soon": "{feature} feature coming soon",
  "@notification_coming_soon": {
    "description": "Coming soon notification",
    "placeholders": {
      "feature": {
        "type": "String",
        "example": "Export Save"
      }
    }
  }
}
```

**Usage in code:**
```dart
Text(AppLocalizations.of(context)!.notification_coming_soon('Export Save'))
```

## Testing Guidelines

### Manual Testing

1. **Language Switching**
   - Open Settings screen
   - Tap "Select Language" button
   - Switch between Chinese and English
   - Verify all text updates immediately

2. **Persistence**
   - Change language to English
   - Close and restart the app
   - Verify English is still selected

3. **First Launch**
   - Clear app data
   - Launch app
   - Verify Chinese is the default language

### Automated Testing

Run the locale provider tests:

```bash
flutter test test/providers/locale_provider_test.dart
```

Tests cover:
- Default locale initialization (Chinese)
- Locale switching and persistence
- Loading saved locale on app restart

### Verification Commands

Check for hardcoded Chinese strings in settings:

```bash
grep -n "Text('.*[一-龥]" lib/screens/settings_screen.dart
```

Expected: No matches (all Chinese text should use AppLocalizations)

## Current Translation Coverage

### Phase 1: Core Screens (✅ Completed - 2026-05-05)

**Translated Screens:**
- ✅ **Splash Screen** (~2 keys) - Game title, loading text
- ✅ **Login Screen** (~15 keys) - Form labels, buttons, error messages
- ✅ **Register Screen** (~12 keys) - Form labels, validation messages
- ✅ **Main Game Screen** (~80+ keys) - Navigation, status displays, dialogs, notifications, menus
- ✅ **Character Info Screen** (~20 keys) - Stats labels, equipment slots

**Total Translation Keys Added:** ~130 keys

**Testing Status:** All Phase 1 screens tested in both Chinese and English. Language switching works instantly. No hardcoded Chinese strings remain in user-facing text (only debug prints and internal item IDs).

### Settings Screen (Previously Completed)
- Audio settings (music, sound effects, volume controls)
- Language settings (language selector)
- Game settings (logout, reset, import/export)
- About section (game info, version, developer)

### Dialogs
- Logout confirmation
- Reset game data confirmation

### Common Elements
- Buttons (confirm, cancel, save, delete, close, back, next)
- Loading states
- Notifications

## Adding a New Language

To add support for a new language (e.g., Japanese):

1. Create new ARB file: `lib/l10n/app_ja.arb`
2. Copy structure from `app_en.arb`
3. Translate all keys to Japanese
4. Add locale to `supportedLocales` in `main.dart`:
   ```dart
   supportedLocales: const [
     Locale('zh', 'CN'),
     Locale('en'),
     Locale('ja'), // Add new locale
   ],
   ```
5. Update language selector in `settings_screen.dart`
6. Add translation keys for the language name
7. Run `flutter gen-l10n`
8. Test thoroughly

## Best Practices

1. **Always use AppLocalizations** - Never hardcode user-facing text
2. **Add descriptions** - Include `@key` metadata with descriptions
3. **Keep keys organized** - Follow the naming convention
4. **Test both languages** - Verify translations in both Chinese and English
5. **Use placeholders** - For dynamic content, use placeholders instead of string concatenation
6. **Regenerate after changes** - Always run `flutter gen-l10n` after modifying ARB files
7. **Commit ARB files** - ARB files should be version controlled, generated files should not

## Future Work

### Phase 2: Gameplay Screens (✅ Completed - 2026-05-06)

**Translated Screens:**
- ✅ **Techniques Screen** (~30 keys) - Tabs, technique cards, learning/upgrade actions, dialogs
- ✅ **Guild Screen** (~50 keys) - Tabs, guild creation, join/leave actions, search, ranking
- ✅ **Guild Chat Screen** (~15 keys) - Chat UI, status indicators, time formatting, messages
- ✅ **Guild Detail Screen** (~30 keys) - Member management, treasury, ranking, dialogs, actions
- ✅ **Forge Screen** (~30 keys) - Realm categories, materials, crafting UI, success rates, buttons

**Total Translation Keys Added:** ~155 keys

**Testing Status:** All Phase 2 screens tested in both Chinese and English. Language switching works instantly. No hardcoded Chinese strings remain in user-facing text.

### Translation Complete! 🎉

All main game screens have been successfully translated to English. The game now fully supports both Chinese and English languages with instant switching.

**Total Screens Translated:** 13 screens
**Total Translation Keys:** ~400+ keys

### Remaining Work (Optional)

**Test Screens (Not User-Facing):**
- Character Animation Test Screen
- Sprite Test Screen

These are development/testing screens and do not need translation for production use.

### Planned Improvements

1. **Expand Coverage**
   - Complete Phase 2 gameplay screens translation
   - Add translations for game mechanics text
   - Translate error messages and tooltips

2. **Additional Languages**
   - Traditional Chinese (zh_TW)
   - Japanese (ja)
   - Korean (ko)

3. **Context-Aware Translations**
   - Gender-specific translations
   - Plural forms handling
   - Date/time formatting per locale

4. **Translation Management**
   - Consider using a translation management platform
   - Implement translation validation tools
   - Add missing translation detection

5. **RTL Support**
   - Add support for right-to-left languages (Arabic, Hebrew)
   - Test layout mirroring

## Troubleshooting

### Translations Not Updating

1. Run `flutter gen-l10n` to regenerate files
2. Restart the app (hot reload may not pick up localization changes)
3. Check that ARB files have valid JSON syntax

### Missing Translation Error

1. Verify the key exists in both ARB files
2. Check spelling and case sensitivity
3. Regenerate localization files

### Language Not Persisting

1. Check SharedPreferences permissions
2. Verify LocaleProvider is properly initialized
3. Check that `locale` is passed to MaterialApp

## Resources

- [Flutter Internationalization Guide](https://docs.flutter.dev/development/accessibility-and-localization/internationalization)
- [ARB File Format](https://github.com/google/app-resource-bundle/wiki/ApplicationResourceBundleSpecification)
- [Intl Package Documentation](https://pub.dev/packages/intl)

## Contact

For questions or issues related to internationalization, please contact the development team or create an issue in the project repository.
