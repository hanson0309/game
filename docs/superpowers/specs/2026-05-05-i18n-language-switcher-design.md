# Internationalization System with Language Switcher

**Date:** 2026-05-05  
**Status:** Approved  
**Author:** Claude (Opus 4.7)

## Overview

Add English language support to the immortal cultivation game and implement a language switcher in the settings screen. Users can toggle between Chinese (中文) and English at runtime, with their preference persisted across app sessions.

## Goals

1. Support both Chinese and English languages throughout the entire app
2. Provide a user-friendly language switcher in the settings screen
3. Persist language preference across app restarts
4. Use Flutter's official internationalization system (intl + ARB files)
5. Ensure type-safe access to translations

## Non-Goals

- Supporting additional languages beyond Chinese and English (can be added later)
- Translating asset file names or image content
- Right-to-left (RTL) language support
- Server-side translation management

## Architecture

### Technology Stack

- **Package:** `flutter_localizations` (built into Flutter SDK) + `intl` package
- **Translation format:** ARB (Application Resource Bundle) files
- **Code generation:** `flutter gen-l10n` command
- **State management:** Provider pattern with `LocaleProvider`
- **Persistence:** SharedPreferences for storing language preference

### Component Structure

```
lib/
├── l10n/
│   ├── app_zh.arb          # Chinese translations (source)
│   └── app_en.arb          # English translations
├── providers/
│   └── locale_provider.dart # Manages locale state
├── main.dart               # Configure localization delegates
└── screens/
    └── settings_screen.dart # Language switcher UI
```

### Data Flow

1. **App Launch:**
   - Load saved language preference from SharedPreferences
   - Initialize LocaleProvider with saved locale (default: Chinese)
   - MaterialApp uses locale from LocaleProvider

2. **Language Switch:**
   - User taps language option in settings
   - Dialog shows available languages
   - User selects new language
   - LocaleProvider updates locale and saves to SharedPreferences
   - MaterialApp rebuilds with new locale
   - All screens automatically update

3. **Translation Access:**
   - Screens use `AppLocalizations.of(context).keyName` to get translated strings
   - Type-safe access prevents typos
   - Compile-time errors if translation key doesn't exist

## Detailed Design

### 1. Configuration Setup

**pubspec.yaml changes:**
```yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: any

flutter:
  generate: true
```

**Create l10n.yaml:**
```yaml
arb-dir: lib/l10n
template-arb-file: app_zh.arb
output-localization-file: app_localizations.dart
```

### 2. Translation Files

**ARB file structure:**
Each translation key follows a hierarchical naming convention:
- `screen_component_element` (e.g., `settings_audio_music`)
- `common_action` (e.g., `common_confirm`, `common_cancel`)
- `game_content_item` (e.g., `realm_qi_refining`, `skill_fireball`)

**Example ARB entries:**
```json
{
  "settings_title": "游戏设置",
  "@settings_title": {
    "description": "Settings screen title"
  },
  "settings_audio_music": "背景音乐",
  "player_level": "等级 {level}",
  "@player_level": {
    "description": "Player level display",
    "placeholders": {
      "level": {
        "type": "int"
      }
    }
  }
}
```

**Translation categories:**
1. **UI Components:** Buttons, labels, titles, tooltips
2. **Game Content:** Realm names, skill names, item names, descriptions
3. **Messages:** Success/error notifications, dialog content
4. **Actions:** Common verbs (confirm, cancel, save, delete, etc.)

### 3. LocaleProvider Implementation

**Responsibilities:**
- Store current locale state
- Load saved locale from SharedPreferences on init
- Save locale changes to SharedPreferences
- Notify listeners when locale changes

**Key methods:**
- `setLocale(Locale locale)` - Update locale and persist
- `Locale get locale` - Get current locale
- `Future<void> loadSavedLocale()` - Load from storage

**Supported locales:**
- `Locale('zh', 'CN')` - Chinese (Simplified)
- `Locale('en', 'US')` - English (US)

### 4. Main App Configuration

**MaterialApp setup:**
```dart
MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: localeProvider.locale,
  // ... rest of config
)
```

**Provider setup:**
Add `LocaleProvider` to the MultiProvider in main.dart, initialized before MaterialApp builds.

### 5. Settings Screen UI

**New section: "语言设置" / "Language Settings"**

Add a new settings card between "音效设置" and "游戏设置" sections.

**UI Components:**
- Card title: "语言设置" with globe icon
- Current language display: Shows "中文 (简体)" or "English"
- Tap action: Opens language selection dialog

**Language Selection Dialog:**
- Title: "选择语言" / "Select Language"
- Options:
  - 🇨🇳 中文 (简体)
  - 🇺🇸 English
- Radio buttons or list tiles
- Confirm button applies change

**Visual feedback:**
- Show checkmark next to current language
- Highlight selected language
- Brief loading indicator during switch (optional)

### 6. Code Migration Strategy

**Phase 1: Setup (no breaking changes)**
- Add dependencies and configuration
- Create ARB files with initial translations
- Generate localization classes
- Add LocaleProvider

**Phase 2: Screen-by-screen migration**
- Start with settings screen (dogfooding)
- Then login/register screens
- Then main game screens
- Finally dialogs and widgets

**Migration pattern for each file:**
```dart
// Before:
Text('游戏设置')

// After:
Text(AppLocalizations.of(context)!.settings_title)
```

**For strings with variables:**
```dart
// Before:
Text('等级 $level')

// After:
Text(AppLocalizations.of(context)!.player_level(level))
```

### 7. Translation Key Naming Convention

**Format:** `category_subcategory_element`

**Categories:**
- `common_` - Shared across app (buttons, actions)
- `settings_` - Settings screen
- `login_` - Login/register screens
- `game_` - Main game screen
- `character_` - Character-related
- `realm_` - Cultivation realms
- `skill_` - Skills and techniques
- `item_` - Items and equipment
- `shop_` - Shop screen
- `guild_` - Guild features
- `achievement_` - Achievements
- `task_` - Tasks/quests
- `battle_` - Combat-related
- `notification_` - Toast messages
- `dialog_` - Dialog content
- `error_` - Error messages

**Examples:**
- `common_confirm` → "确定" / "Confirm"
- `settings_audio_title` → "音效设置" / "Audio Settings"
- `realm_qi_refining` → "炼气期" / "Qi Refining"
- `notification_level_up` → "恭喜升级！" / "Level Up!"

### 8. Handling Special Cases

**Player-generated content:**
- Player names, guild names remain as-is (no translation)
- Store in original language entered by user

**Numbers and dates:**
- Use intl's NumberFormat and DateFormat
- Automatically formats based on locale

**Plurals:**
ARB supports plural forms:
```json
{
  "items_count": "{count, plural, =0{no items} =1{1 item} other{{count} items}}",
  "@items_count": {
    "placeholders": {
      "count": {"type": "int"}
    }
  }
}
```

**Long text:**
For multi-line descriptions, use `\n` in ARB files or break into multiple keys if needed.

## Testing Plan

### Manual Testing Checklist

1. **Language Switching:**
   - [ ] Switch from Chinese to English in settings
   - [ ] Switch from English to Chinese in settings
   - [ ] Verify all visible text updates immediately
   - [ ] Restart app and verify language persists

2. **Screen Coverage:**
   - [ ] Settings screen displays correctly in both languages
   - [ ] Login/register screens work in both languages
   - [ ] Main game screen shows translated content
   - [ ] All dialogs display correct language
   - [ ] Notifications show correct language

3. **Edge Cases:**
   - [ ] First launch defaults to Chinese
   - [ ] Long English text doesn't overflow UI
   - [ ] Numbers format correctly (e.g., 1,000 vs 1.000)
   - [ ] Dynamic content (player names) displays correctly

4. **Persistence:**
   - [ ] Language choice survives app restart
   - [ ] Language choice survives app update
   - [ ] Clearing app data resets to default (Chinese)

### Automated Testing

- Unit tests for LocaleProvider
- Widget tests for language switcher UI
- Integration tests for full language switch flow

## Implementation Phases

### Phase 1: Foundation (Setup)
1. Add dependencies to pubspec.yaml
2. Create l10n.yaml configuration
3. Create initial ARB files with a few test strings
4. Run code generation and verify it works
5. Create LocaleProvider class
6. Update main.dart with localization delegates

### Phase 2: Settings Screen
1. Extract all Chinese strings from settings_screen.dart to ARB
2. Add English translations
3. Update settings_screen.dart to use AppLocalizations
4. Add language switcher UI
5. Test language switching in settings

### Phase 3: Core Screens
1. Login screen
2. Register screen
3. Character creation screen
4. Main game screen (yinian_game_screen.dart)
5. Character info screen

### Phase 4: Secondary Screens
1. Shop screen
2. Forge screen
3. Guild screens
4. Achievement screen
5. Task screen
6. Technique screen
7. Statistics screen
8. Map screen

### Phase 5: Widgets & Dialogs
1. Common widgets (buttons, cards, progress bars)
2. Character stats panel
3. Equipment panel
4. Inventory dialog
5. All confirmation dialogs
6. Floating notifications

### Phase 6: Game Content
1. Cultivation realm names
2. Skill and technique names/descriptions
3. Item names and descriptions
4. Achievement titles and descriptions
5. Task descriptions
6. Enemy names
7. Shop item descriptions

### Phase 7: Polish & Testing
1. Review all translations for consistency
2. Fix any UI layout issues with English text
3. Add missing translations
4. Comprehensive testing
5. Update documentation

## Success Criteria

1. ✅ All user-facing text is translatable
2. ✅ Language switcher works smoothly without app restart
3. ✅ Language preference persists across sessions
4. ✅ No hardcoded strings remain in Dart files
5. ✅ UI layouts accommodate both Chinese and English text
6. ✅ Type-safe translation access (compile-time checks)
7. ✅ All screens tested in both languages

## Future Enhancements

- Add more languages (Japanese, Korean, etc.)
- Crowdsource translations via community
- Add language-specific fonts for better typography
- Support regional variants (zh_TW for Traditional Chinese)
- Add translation management tool/dashboard
- Support dynamic translation updates without app update

## References

- [Flutter Internationalization Guide](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)
- [ARB File Format Specification](https://github.com/google/app-resource-bundle)
- [intl Package Documentation](https://pub.dev/packages/intl)
