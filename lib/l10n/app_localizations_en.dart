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

  @override
  String get main_nav_cultivation => 'Cultivation';

  @override
  String get main_nav_character => 'Character';

  @override
  String get main_nav_technique => 'Technique';

  @override
  String get main_nav_guild => 'Guild';

  @override
  String get main_nav_shop => 'Shop';

  @override
  String get main_nav_battle => 'Battle';

  @override
  String get main_tooltip_more => 'More';

  @override
  String get main_tooltip_music_start => 'Click to start music';

  @override
  String get main_tooltip_music_off => 'Click to turn off music';

  @override
  String get main_tooltip_music_on => 'Click to turn on music';

  @override
  String get main_menu_task => 'Tasks';

  @override
  String get main_menu_achievement => 'Achievements';

  @override
  String get main_menu_world_boss => 'World Boss';

  @override
  String get main_menu_settings => 'Settings';

  @override
  String get main_menu_cloud_test => 'Cloud Test';

  @override
  String get main_notif_music_started => '🎵 Audio system started';

  @override
  String get main_notif_music_off => '🔇 Music turned off';

  @override
  String get main_notif_music_on => '🎵 Music turned on';

  @override
  String get main_notif_music_hint =>
      '🎵 Click the music button in the top right to start background music';

  @override
  String get main_notif_test_materials =>
      '🎁 Test materials added!\nSpirit Grass x10, Blood Lotus x8, Blue Crystal x6\nIron Ore x15, Steel x12, Magic Crystal x5\nSpirit Stones +500';

  @override
  String get main_tooltip_test_materials => 'Add test materials';

  @override
  String main_breakthrough_next(int years) {
    return 'Next Breakthrough: $years Dao Years';
  }

  @override
  String get main_breakthrough_time_title => 'Real Breakthrough Time';

  @override
  String get main_breakthrough_time_completed => 'Breakthrough completed!';

  @override
  String main_breakthrough_time_hours(int hours, int minutes, int seconds) {
    return '${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String main_breakthrough_time_minutes(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String main_breakthrough_time_seconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get main_pill_no_pills => '💊 You have no experience pills';

  @override
  String get main_pill_dialog_title => 'Use Experience Pill';

  @override
  String get main_pill_current_count => 'Current Amount:';

  @override
  String main_pill_count_value(int count) {
    return '$count pills';
  }

  @override
  String main_pill_use_count(int count) {
    return 'Use Amount: $count';
  }

  @override
  String main_pill_effect_preview(int exp) {
    return 'Gain $exp experience points';
  }

  @override
  String get main_pill_use_confirm => 'Confirm Use';

  @override
  String main_pill_use_success(int count, int exp) {
    return '💊 Successfully used $count experience pills, gained $exp experience points';
  }

  @override
  String get main_pill_use_failed =>
      '💊 Use failed, insufficient experience pills';

  @override
  String get main_pharmacy_title => 'Pharmacy - Pill Crafting';

  @override
  String get main_pharmacy_exp_pill => 'Experience Pill';

  @override
  String get main_pharmacy_exp_pill_desc => 'Gain 50 experience points';

  @override
  String get main_pharmacy_healing_pill => 'Healing Pill';

  @override
  String get main_pharmacy_healing_pill_desc => 'Restore 100 health points';

  @override
  String get main_pharmacy_mana_pill => 'Mana Pill';

  @override
  String get main_pharmacy_mana_pill_desc => 'Restore 80 mana points';

  @override
  String get main_pharmacy_materials_needed => 'Materials Needed:';

  @override
  String get main_pharmacy_craft_button => 'Craft';

  @override
  String main_craft_success(String item) {
    return '🧪 Successfully crafted $item!';
  }

  @override
  String main_craft_insufficient_stones(int needed) {
    return '💎 Insufficient spirit stones! Need $needed spirit stones';
  }

  @override
  String main_craft_insufficient_material(
    String material,
    int needed,
    int current,
  ) {
    return '🧪 Insufficient $material! Need $needed, only have $current';
  }

  @override
  String get main_blacksmith_title => 'Blacksmith';

  @override
  String get main_blacksmith_tab_craft => 'Weapon Forging';

  @override
  String get main_blacksmith_tab_enhance => 'Equipment Enhancement';

  @override
  String get main_blacksmith_iron_sword => 'Iron Sword';

  @override
  String get main_blacksmith_iron_sword_desc => 'Attack +15';

  @override
  String get main_blacksmith_steel_blade => 'Steel Blade';

  @override
  String get main_blacksmith_steel_blade_desc => 'Attack +25';

  @override
  String get main_blacksmith_magic_staff => 'Magic Staff';

  @override
  String get main_blacksmith_magic_staff_desc => 'Mana +30';

  @override
  String get main_blacksmith_forge_button => 'Forge';

  @override
  String main_forge_success(String weapon) {
    return '⚔️ Successfully forged $weapon!';
  }

  @override
  String main_forge_insufficient_material(
    String material,
    int needed,
    int current,
  ) {
    return '🔨 Insufficient $material! Need $needed, only have $current';
  }

  @override
  String get main_enhance_empty_title => 'No equipment in inventory';

  @override
  String get main_enhance_empty_subtitle => 'Explore the map to get equipment!';

  @override
  String get main_enhance_select_title => 'Select equipment to synthesize';

  @override
  String get main_enhance_requirements =>
      'Need 3 same equipment • Cost 100 spirit stones • +30% attributes';

  @override
  String get main_enhance_can_synthesize => 'Can Synthesize';

  @override
  String get main_enhance_dialog_title => 'Equipment Synthesis';

  @override
  String get main_enhance_dialog_confirm => 'Confirm synthesis?';

  @override
  String main_enhance_dialog_cost(int cost) {
    return 'Cost: $cost spirit stones';
  }

  @override
  String get main_enhance_dialog_bonus => 'Attribute Boost: +30%';

  @override
  String main_enhance_dialog_input(String name) {
    return '3x $name';
  }

  @override
  String main_enhance_dialog_output(String name) {
    return '1x stronger $name';
  }

  @override
  String get main_enhance_dialog_synthesize => 'Synthesize';

  @override
  String get main_enhance_insufficient_stones => 'Insufficient spirit stones!';

  @override
  String get main_enhance_insufficient_equipment => 'Need 3 same equipment!';

  @override
  String main_enhance_success(String name) {
    return '✨ Synthesis successful! Obtained $name';
  }

  @override
  String get character_stats_title => 'Attributes';

  @override
  String get character_stats_attack => 'Attack';

  @override
  String get character_stats_defense => 'Defense';

  @override
  String get character_stats_health => 'Health';

  @override
  String get character_stats_mana => 'Mana';

  @override
  String get character_cultivation_title => 'Cultivation';

  @override
  String get character_cultivation_realm => 'Realm';

  @override
  String get character_cultivation_level => 'Level';

  @override
  String get character_cultivation_exp => 'Experience';

  @override
  String get character_resources_title => 'Resources';

  @override
  String get character_resources_spirit_stones => 'Spirit Stones';

  @override
  String get character_health_bar => 'Health';

  @override
  String get character_mana_bar => 'Mana';

  @override
  String get character_equipment_weapon => 'Weapon';

  @override
  String get character_equipment_armor => 'Armor';

  @override
  String get character_equipment_shoes => 'Shoes';

  @override
  String get character_equipment_gloves => 'Gloves';

  @override
  String get character_equipment_hat => 'Hat';

  @override
  String get character_equipment_accessory1 => 'Accessory 1';

  @override
  String get character_equipment_accessory2 => 'Accessory 2';

  @override
  String get character_equipment_accessory3 => 'Accessory 3';

  @override
  String get character_auto_equip_button => 'Auto Equip';

  @override
  String character_auto_equip_success(int count) {
    return '✨ Auto equip complete! Equipped $count items';
  }

  @override
  String get character_auto_equip_no_items => '💡 No equipment found to equip';

  @override
  String get character_auto_equip_complete => '✨ Auto equip complete!';

  @override
  String character_auto_equip_equipped_count(int count) {
    return 'Equipped $count items';
  }

  @override
  String character_auto_equip_replaced_count(int count) {
    return 'Replaced $count items';
  }

  @override
  String get character_auto_equip_best_config =>
      '💡 Current equipment is already optimal';

  @override
  String character_equip_success(String name) {
    return '✨ Equipped: $name';
  }

  @override
  String get character_unequip_success => '📦 Equipment unequipped';

  @override
  String get character_dialog_unequip => 'Unequip';

  @override
  String character_dialog_select_equipment(String slot) {
    return 'Select $slot';
  }

  @override
  String character_dialog_select_to_equip(String slot) {
    return 'Select $slot to equip';
  }

  @override
  String character_dialog_no_available(String slot) {
    return 'No $slot available in inventory';
  }

  @override
  String character_synthesis_equip_slot(String slot, String name) {
    return 'Equip $slot: $name';
  }

  @override
  String character_synthesis_replace_slot(
    String slot,
    String oldName,
    String newName,
  ) {
    return 'Replace $slot: $oldName → $newName';
  }

  @override
  String get map_death_title => 'You Are Dead';

  @override
  String get map_respawn_countdown => 'seconds until respawn';

  @override
  String map_enemies_count(int count) {
    return 'Enemies: $count';
  }

  @override
  String map_nearest_enemy(int distance) {
    return 'Nearest Enemy: $distance';
  }

  @override
  String get boss_room_title => 'World Boss Room';

  @override
  String get boss_room_no_character =>
      'Please create or load a character first';

  @override
  String get boss_room_damage_ranking => 'Damage Ranking';

  @override
  String get boss_room_unknown_boss => 'Unknown Boss';

  @override
  String get boss_room_status_defeated => 'Defeated, waiting for respawn';

  @override
  String get boss_room_status_not_spawned => 'Boss not spawned';

  @override
  String get boss_room_status_fighting => 'In Combat';

  @override
  String get boss_room_my_status => 'My Status';

  @override
  String boss_room_health(String current, String max) {
    return 'HP: $current / $max';
  }

  @override
  String boss_room_realm(String realm) {
    return 'Realm: $realm';
  }

  @override
  String get boss_room_attack_button => 'Attack Boss';

  @override
  String get boss_room_auto_attack => 'Auto Attack';

  @override
  String get boss_room_no_damage_data => 'No damage data yet';

  @override
  String get achievement_title => 'Achievement System';

  @override
  String get achievement_tab_all => 'All';

  @override
  String get achievement_tab_cultivation => 'Cultivation';

  @override
  String get achievement_tab_combat => 'Combat';

  @override
  String get achievement_tab_technique => 'Technique';

  @override
  String get achievement_tab_equipment => 'Equipment';

  @override
  String get achievement_tab_general => 'General';

  @override
  String get achievement_stat_total => 'Total';

  @override
  String get achievement_stat_completed => 'Completed';

  @override
  String get achievement_stat_unclaimed => 'Claimable';

  @override
  String get achievement_stat_completion => 'Completion';

  @override
  String get achievement_claim_button => 'Claim';

  @override
  String achievement_progress(int current, int target) {
    return 'Progress: $current / $target';
  }

  @override
  String achievement_reward_spirit_stones(int amount) {
    return 'Spirit Stones +$amount';
  }

  @override
  String achievement_reward_cultivation_points(int amount) {
    return 'Cultivation Points +$amount';
  }

  @override
  String achievement_reward_label(String rewards) {
    return 'Reward: $rewards';
  }

  @override
  String get achievement_rarity_common => 'Common';

  @override
  String get achievement_rarity_rare => 'Rare';

  @override
  String get achievement_rarity_epic => 'Epic';

  @override
  String get achievement_rarity_legendary => 'Legendary';

  @override
  String get achievement_reward_name_spirit_stones => 'Spirit Stones';

  @override
  String get achievement_reward_name_cultivation_points => 'Cultivation Points';
}
