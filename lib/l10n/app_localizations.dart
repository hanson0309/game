import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// Settings screen title
  ///
  /// In zh, this message translates to:
  /// **'游戏设置'**
  String get settings_title;

  /// Audio settings card title
  ///
  /// In zh, this message translates to:
  /// **'音效设置'**
  String get settings_audio_title;

  /// Background music toggle
  ///
  /// In zh, this message translates to:
  /// **'背景音乐'**
  String get settings_audio_music;

  /// Background music description
  ///
  /// In zh, this message translates to:
  /// **'开启/关闭背景音乐'**
  String get settings_audio_music_desc;

  /// Music volume slider
  ///
  /// In zh, this message translates to:
  /// **'音乐音量'**
  String get settings_audio_music_volume;

  /// Music volume description
  ///
  /// In zh, this message translates to:
  /// **'调节背景音乐音量'**
  String get settings_audio_music_volume_desc;

  /// Sound effects toggle
  ///
  /// In zh, this message translates to:
  /// **'音效'**
  String get settings_audio_sfx;

  /// Sound effects description
  ///
  /// In zh, this message translates to:
  /// **'开启/关闭游戏音效'**
  String get settings_audio_sfx_desc;

  /// SFX volume slider
  ///
  /// In zh, this message translates to:
  /// **'音效音量'**
  String get settings_audio_sfx_volume;

  /// SFX volume description
  ///
  /// In zh, this message translates to:
  /// **'调节游戏音效音量'**
  String get settings_audio_sfx_volume_desc;

  /// Test sound effects button
  ///
  /// In zh, this message translates to:
  /// **'测试音效'**
  String get settings_audio_test_sfx;

  /// Test music button
  ///
  /// In zh, this message translates to:
  /// **'测试音乐'**
  String get settings_audio_test_music;

  /// Language settings card title
  ///
  /// In zh, this message translates to:
  /// **'语言设置'**
  String get settings_language_title;

  /// Current language label
  ///
  /// In zh, this message translates to:
  /// **'当前语言'**
  String get settings_language_current;

  /// Select language action
  ///
  /// In zh, this message translates to:
  /// **'选择语言'**
  String get settings_language_select;

  /// Game settings card title
  ///
  /// In zh, this message translates to:
  /// **'游戏设置'**
  String get settings_game_title;

  /// Logout button
  ///
  /// In zh, this message translates to:
  /// **'登出账号'**
  String get settings_game_logout;

  /// Logout description
  ///
  /// In zh, this message translates to:
  /// **'退出当前账号并返回登录界面'**
  String get settings_game_logout_desc;

  /// Reset game data button
  ///
  /// In zh, this message translates to:
  /// **'重置游戏数据'**
  String get settings_game_reset;

  /// Reset game description
  ///
  /// In zh, this message translates to:
  /// **'清除所有游戏进度和数据'**
  String get settings_game_reset_desc;

  /// Confirm button
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get common_confirm;

  /// Cancel button
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get common_cancel;

  /// Save button
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get common_save;

  /// Delete button
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get common_delete;

  /// Close button
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get common_close;

  /// Back button
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get common_back;

  /// Next button
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get common_next;

  /// Loading message
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get common_loading;

  /// Logout dialog title
  ///
  /// In zh, this message translates to:
  /// **'登出账号'**
  String get dialog_logout_title;

  /// Logout dialog message
  ///
  /// In zh, this message translates to:
  /// **'确定要退出当前账号吗？\n您可以稍后重新登录继续游戏。'**
  String get dialog_logout_message;

  /// Reset game dialog title
  ///
  /// In zh, this message translates to:
  /// **'重置游戏数据'**
  String get dialog_reset_title;

  /// Reset game dialog message
  ///
  /// In zh, this message translates to:
  /// **'确定要重置所有游戏数据吗？此操作不可撤销！'**
  String get dialog_reset_message;

  /// Reset success notification
  ///
  /// In zh, this message translates to:
  /// **'游戏数据已重置'**
  String get notification_reset_success;

  /// Coming soon notification
  ///
  /// In zh, this message translates to:
  /// **'{feature} 功能即将推出'**
  String notification_coming_soon(String feature);

  /// Export save button
  ///
  /// In zh, this message translates to:
  /// **'导出存档'**
  String get settings_game_export;

  /// Export save description
  ///
  /// In zh, this message translates to:
  /// **'导出游戏存档数据'**
  String get settings_game_export_desc;

  /// Import save button
  ///
  /// In zh, this message translates to:
  /// **'导入存档'**
  String get settings_game_import;

  /// Import save description
  ///
  /// In zh, this message translates to:
  /// **'导入游戏存档数据'**
  String get settings_game_import_desc;

  /// About game card title
  ///
  /// In zh, this message translates to:
  /// **'关于游戏'**
  String get settings_about_title;

  /// Game name label
  ///
  /// In zh, this message translates to:
  /// **'游戏名称'**
  String get settings_about_game_name;

  /// Game name value
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get settings_about_game_name_value;

  /// Version label
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get settings_about_version;

  /// Developer label
  ///
  /// In zh, this message translates to:
  /// **'开发者'**
  String get settings_about_developer;

  /// Engine label
  ///
  /// In zh, this message translates to:
  /// **'引擎'**
  String get settings_about_engine;

  /// Check for updates button
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get settings_about_check_update;

  /// Check for updates description
  ///
  /// In zh, this message translates to:
  /// **'检查是否有新版本'**
  String get settings_about_check_update_desc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
