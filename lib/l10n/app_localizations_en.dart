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
  String get languageChineseSimplified => '中文 (简体)';

  @override
  String get languageEnglish => 'English';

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

  @override
  String get dialog_logout_title => 'Logout';

  @override
  String get dialog_logout_message =>
      'Are you sure you want to logout?\nYou can login again later to continue your game.';

  @override
  String get dialog_reset_title => 'Reset Game Data';

  @override
  String get dialog_reset_message =>
      'Are you sure you want to reset all game data? This action cannot be undone!';

  @override
  String get notification_reset_success => 'Game data has been reset';

  @override
  String notification_coming_soon(String feature) {
    return '$feature feature coming soon';
  }

  @override
  String get settings_game_export => 'Export Save';

  @override
  String get settings_game_export_desc => 'Export game save data';

  @override
  String get settings_game_import => 'Import Save';

  @override
  String get settings_game_import_desc => 'Import game save data';

  @override
  String get settings_about_title => 'About Game';

  @override
  String get settings_about_game_name => 'Game Name';

  @override
  String get settings_about_game_name_value => 'Immortal Cultivation';

  @override
  String get settings_about_version => 'Version';

  @override
  String get settings_about_developer => 'Developer';

  @override
  String get settings_about_engine => 'Engine';

  @override
  String get settings_about_check_update => 'Check for Updates';

  @override
  String get settings_about_check_update_desc =>
      'Check if new version is available';

  @override
  String get splash_game_title => 'Immortal Cultivation';

  @override
  String get splash_loading => 'Starting...';

  @override
  String get login_game_title => 'Immortal Cultivation';

  @override
  String get login_welcome => 'Welcome back, Fellow Cultivator';

  @override
  String get login_card_title => 'Account Login';

  @override
  String get login_form_username => 'Username';

  @override
  String get login_form_username_hint => 'Please enter username';

  @override
  String get login_form_password => 'Password';

  @override
  String get login_form_password_hint => 'Please enter password';

  @override
  String get login_button_submit => 'Login';

  @override
  String get login_no_account => 'Don\'t have an account?';

  @override
  String get login_register_link => 'Register Now';

  @override
  String get login_error_empty => 'Please enter username and password';

  @override
  String get login_error_invalid => 'Invalid username or password';

  @override
  String get login_error_failed => 'Login failed: ';

  @override
  String get login_error_connection =>
      'Cannot connect to server\nPlease check network connection';

  @override
  String get login_error_timeout =>
      'Connection timeout\nPlease check network status';

  @override
  String get login_button_quick => 'Quick Login';

  @override
  String get login_button_create_account => 'Create New Account';

  @override
  String get login_hint_use_credentials => 'Use account credentials to login';

  @override
  String get register_game_title => 'Immortal Cultivation';

  @override
  String get register_subtitle => 'Create Your Cultivation Account';

  @override
  String get register_card_title => 'Account Registration';

  @override
  String get register_form_username => 'Username';

  @override
  String get register_form_username_hint =>
      '4-20 characters, letters, numbers, underscore';

  @override
  String get register_form_password => 'Password';

  @override
  String get register_form_password_hint => '6-50 characters';

  @override
  String get register_form_confirm_password => 'Confirm Password';

  @override
  String get register_form_confirm_password_hint => 'Enter password again';

  @override
  String get register_button_next => 'Next: Create Character';

  @override
  String get register_hint_next_step =>
      'You will enter character creation after registration';

  @override
  String get register_error_empty => 'Please fill in all fields';

  @override
  String get register_error_username_format =>
      'Invalid username format\n4-20 characters, letters, numbers, underscore only';

  @override
  String get register_error_password_length =>
      'Password length must be between 6-50 characters';

  @override
  String get register_error_password_mismatch => 'Passwords do not match';

  @override
  String get register_error_failed => 'Registration failed: ';
}
