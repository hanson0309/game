// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings_title => 'Game Settings';

  @override
  String get settings_audio_title => 'Audio Settings';

  @override
  String get settings_audio_music => 'Background Music';

  @override
  String get settings_audio_music_desc => 'Enable/disable background music';

  @override
  String get settings_audio_music_volume => 'Music Volume';

  @override
  String get settings_audio_music_volume_desc =>
      'Adjust background music volume';

  @override
  String get settings_audio_sfx => 'Sound Effects';

  @override
  String get settings_audio_sfx_desc => 'Enable/disable game sound effects';

  @override
  String get settings_audio_sfx_volume => 'SFX Volume';

  @override
  String get settings_audio_sfx_volume_desc => 'Adjust sound effects volume';

  @override
  String get settings_audio_test_sfx => 'Test SFX';

  @override
  String get settings_audio_test_music => 'Test Music';

  @override
  String get settings_language_title => 'Language Settings';

  @override
  String get settings_language_current => 'Current Language';

  @override
  String get settings_language_select => 'Select Language';

  @override
  String get settings_game_title => 'Game Settings';

  @override
  String get settings_game_logout => 'Logout';

  @override
  String get settings_game_logout_desc =>
      'Exit current account and return to login';

  @override
  String get settings_game_reset => 'Reset Game Data';

  @override
  String get settings_game_reset_desc => 'Clear all game progress and data';

  @override
  String get common_confirm => 'Confirm';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_close => 'Close';

  @override
  String get common_back => 'Back';

  @override
  String get common_next => 'Next';

  @override
  String get common_loading => 'Loading...';
}
