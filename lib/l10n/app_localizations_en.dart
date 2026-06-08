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

  @override
  String get technique_title => 'Technique Manual';

  @override
  String get technique_tab_learned => 'Learned';

  @override
  String get technique_tab_available => 'Available';

  @override
  String get technique_tab_shop => 'Shop';

  @override
  String get technique_empty_learned => 'Haven\'t learned any techniques yet';

  @override
  String get technique_empty_learned_hint =>
      'Go to the technique shop to learn some basic techniques!';

  @override
  String technique_level_progress(int current, int max) {
    return 'Level: $current/$max';
  }

  @override
  String technique_button_upgrade(int cost) {
    return 'Upgrade ($cost Points)';
  }

  @override
  String get technique_all_learned => 'Learned all techniques!';

  @override
  String get technique_all_learned_desc =>
      'You have mastered all technique manuals';

  @override
  String technique_cost(int cost) {
    return 'Cost: $cost Cultivation Points';
  }

  @override
  String technique_button_learn(int cost) {
    return 'Learn ($cost Points)';
  }

  @override
  String get technique_resource_cultivation_points => 'Cultivation Points';

  @override
  String get technique_resource_spirit_stones => 'Spirit Stones';

  @override
  String get technique_category_cultivation => 'Cultivation Techniques';

  @override
  String get technique_category_combat => 'Combat Skills';

  @override
  String get technique_category_support => 'Support Skills';

  @override
  String technique_learn_success(String name) {
    return 'Successfully learned $name!';
  }

  @override
  String get technique_learn_failed =>
      'Learning failed, insufficient cultivation points or already learned';

  @override
  String get technique_upgrade_coming_soon =>
      'Technique upgrade feature in development...';

  @override
  String technique_dialog_type(String type) {
    return 'Type: $type';
  }

  @override
  String technique_dialog_rarity(String rarity) {
    return 'Rarity: $rarity';
  }

  @override
  String technique_dialog_cost(int cost) {
    return 'Cost: $cost Cultivation Points';
  }

  @override
  String get technique_type_cultivation => 'Cultivation Technique';

  @override
  String get technique_type_combat => 'Combat Skill';

  @override
  String get technique_type_support => 'Support Skill';

  @override
  String get technique_rarity_common => 'Common';

  @override
  String get technique_rarity_rare => 'Rare';

  @override
  String get technique_rarity_epic => 'Epic';

  @override
  String get technique_rarity_legendary => 'Legendary';

  @override
  String get technique_rarity_mythic => 'Mythic';

  @override
  String get guild_title => 'Guild';

  @override
  String get guild_tab_my_guild => 'My Guild';

  @override
  String get guild_tab_search => 'Search Guild';

  @override
  String get guild_tab_ranking => 'Ranking';

  @override
  String get guild_error_retry => 'Retry';

  @override
  String get guild_empty_not_joined => 'You haven\'t joined a guild yet';

  @override
  String get guild_button_create => 'Create Guild';

  @override
  String get guild_button_search => 'Search Guild';

  @override
  String guild_info_name(String name) {
    return 'Guild: $name';
  }

  @override
  String guild_info_level_members(int level, int current, int max) {
    return 'Level $level | Members $current/$max';
  }

  @override
  String get guild_button_view_details => 'View Details';

  @override
  String get guild_button_leave => 'Leave Guild';

  @override
  String get guild_dialog_create_title => 'Create Guild';

  @override
  String guild_dialog_create_cost(int cost) {
    return 'Creating a guild costs $cost spirit stones';
  }

  @override
  String get guild_dialog_name_label => 'Guild Name';

  @override
  String get guild_dialog_name_hint => 'Enter guild name';

  @override
  String get guild_dialog_create_button => 'Create';

  @override
  String guild_notif_insufficient_stones(int cost) {
    return 'Insufficient spirit stones! Creating a guild requires $cost spirit stones';
  }

  @override
  String get guild_notif_sync_failed =>
      'Failed to sync player data, please check network connection';

  @override
  String get guild_notif_create_success => 'Guild created successfully!';

  @override
  String get guild_notif_create_failed =>
      'Failed to create guild, please try again';

  @override
  String get guild_dialog_join_title => 'Join Guild';

  @override
  String guild_dialog_join_confirm(String name) {
    return 'Are you sure you want to join $name?';
  }

  @override
  String get guild_notif_join_success => 'Successfully joined guild!';

  @override
  String get guild_notif_join_failed =>
      'Failed to join guild, please try again';

  @override
  String get guild_dialog_apply_title => 'Apply to Join Guild';

  @override
  String guild_dialog_apply_guild(String name) {
    return 'Guild: $name';
  }

  @override
  String get guild_dialog_apply_message_label =>
      'Application Message (Optional)';

  @override
  String get guild_dialog_apply_message_hint =>
      'Introduce yourself to the guild leader';

  @override
  String get guild_dialog_apply_button => 'Submit Application';

  @override
  String get guild_notif_apply_submitted =>
      'Application submitted! Please wait for guild leader approval\n(This feature requires backend support, currently using direct join)';

  @override
  String get guild_dialog_leave_title => 'Leave Guild';

  @override
  String guild_dialog_leave_confirm(String name) {
    return 'Are you sure you want to leave $name?';
  }

  @override
  String get guild_notif_leader_cannot_leave =>
      'Guild leader cannot leave, please transfer leadership or disband the guild first';

  @override
  String get guild_notif_leave_success => 'Left guild';

  @override
  String get guild_notif_leave_failed =>
      'Failed to leave guild, please try again';

  @override
  String get guild_search_label => 'Search Guild';

  @override
  String get guild_search_hint => 'Enter guild name';

  @override
  String get guild_search_button => 'Search';

  @override
  String get guild_search_empty => 'No results, try searching for other guilds';

  @override
  String guild_search_level_members(int level, int current, int max) {
    return 'Level $level | Members $current/$max';
  }

  @override
  String guild_search_total_power(int power) {
    return 'Total Power: $power';
  }

  @override
  String get guild_search_status_joined => 'Joined';

  @override
  String get guild_search_status_full => 'Full';

  @override
  String get guild_search_button_join => 'Join';

  @override
  String get guild_search_button_apply => 'Apply';

  @override
  String get guild_ranking_empty => 'No data';

  @override
  String guild_ranking_leader(String name) {
    return 'Leader: $name';
  }

  @override
  String guild_ranking_level_members(int level, int count) {
    return 'Level $level | Members $count';
  }

  @override
  String get guild_ranking_total_power => 'Total Power';

  @override
  String get guild_ranking_unknown_guild => 'Unknown Guild';

  @override
  String get guild_ranking_unknown_leader => 'Unknown';

  @override
  String guild_chat_title(String guildName) {
    return '$guildName - Chat';
  }

  @override
  String get guild_chat_status_realtime => 'Realtime';

  @override
  String get guild_chat_status_polling => 'Polling';

  @override
  String get guild_chat_empty_title => 'No chat history';

  @override
  String get guild_chat_empty_hint => 'Send the first message!';

  @override
  String get guild_chat_input_hint => 'Type a message...';

  @override
  String get guild_chat_send_failed => 'Failed to send, please try again';

  @override
  String get guild_chat_time_just_now => 'Just now';

  @override
  String guild_chat_time_minutes_ago(int minutes) {
    return '$minutes minutes ago';
  }

  @override
  String guild_chat_time_hours_ago(int hours) {
    return '$hours hours ago';
  }

  @override
  String get guild_chat_unknown_player => 'Unknown';

  @override
  String get guild_detail_chat_tooltip => 'Guild Chat';

  @override
  String get guild_detail_tab_members => 'Members';

  @override
  String get guild_detail_tab_treasury => 'Treasury';

  @override
  String get guild_detail_tab_ranking => 'Ranking';

  @override
  String get guild_detail_info_leader => 'Leader';

  @override
  String get guild_detail_info_members => 'Members';

  @override
  String get guild_detail_info_total_power => 'Total Power';

  @override
  String get guild_detail_info_announcement => 'Announcement:';

  @override
  String guild_detail_info_level(int level) {
    return 'Level $level';
  }

  @override
  String get guild_detail_unknown => 'Unknown';

  @override
  String get guild_detail_members_list => 'Member List';

  @override
  String guild_detail_contribution(int amount) {
    return 'Contribution: $amount';
  }

  @override
  String get guild_detail_action_promote => 'Promote to Elder';

  @override
  String get guild_detail_action_demote => 'Demote Elder';

  @override
  String get guild_detail_action_kick => 'Kick from Guild';

  @override
  String get guild_detail_action_transfer_leader => 'Transfer Leader';

  @override
  String get guild_detail_treasury_title => 'Guild Treasury';

  @override
  String get guild_detail_treasury_spirit_stones => 'Spirit Stones';

  @override
  String get guild_detail_treasury_loading => 'Loading...';

  @override
  String get guild_detail_donate_button => 'Donate Spirit Stones';

  @override
  String get guild_detail_ranking_empty => 'No data';

  @override
  String get guild_detail_role_leader => 'Leader';

  @override
  String get guild_detail_role_elder => 'Elder';

  @override
  String get guild_detail_role_member => 'Member';

  @override
  String guild_detail_contribution_amount(int amount) {
    return '$amount Contribution';
  }

  @override
  String get guild_detail_menu_edit_announcement => 'Edit Announcement';

  @override
  String get guild_detail_menu_leave_guild => 'Leave Guild';

  @override
  String get guild_detail_dialog_edit_announcement => 'Edit Announcement';

  @override
  String get guild_detail_announcement_updated => 'Announcement updated';

  @override
  String get guild_detail_update_failed => 'Update failed';

  @override
  String guild_detail_confirm_action(String action) {
    return 'Confirm $action';
  }

  @override
  String guild_detail_action_success(String action) {
    return '$action successful';
  }

  @override
  String guild_detail_action_failed(String action) {
    return '$action failed';
  }

  @override
  String get guild_detail_donate_dialog_title => 'Donate Spirit Stones';

  @override
  String get guild_detail_insufficient_stones => 'Insufficient spirit stones';

  @override
  String get guild_detail_donate_failed => 'Donation failed';

  @override
  String get guild_detail_leave_dialog_title => 'Leave Guild';

  @override
  String get guild_detail_leave_success => 'Left guild';

  @override
  String get guild_detail_leave_failed => 'Failed to leave guild';

  @override
  String get forge_title => 'Forge';

  @override
  String get forge_loading => 'Loading player data...';

  @override
  String get forge_realm_qi_refining => 'Qi Refining';

  @override
  String get forge_realm_foundation => 'Foundation Establishment';

  @override
  String get forge_realm_golden_core => 'Golden Core';

  @override
  String forge_success_rate(int rate) {
    return 'Success Rate: $rate%';
  }

  @override
  String forge_spirit_stones(int amount) {
    return '$amount Spirit Stones';
  }

  @override
  String get forge_materials_required => 'Required Materials';

  @override
  String get forge_spirit_stone_cost => 'Spirit Stone Cost';

  @override
  String get forge_crafting => 'Crafting...';

  @override
  String get forge_button_start => 'Start Crafting';

  @override
  String get forge_button_insufficient => 'Insufficient Materials';

  @override
  String get forge_select_recipe => 'Select a Recipe';

  @override
  String get forge_material_beast_hide => 'Beast Hide';

  @override
  String get forge_material_beast_bone => 'Beast Bone';

  @override
  String get forge_material_beast_fang => 'Beast Fang';

  @override
  String get forge_material_beast_blood => 'Beast Blood Essence';

  @override
  String get forge_material_beast_core => 'Beast Core';

  @override
  String get forge_material_magic_crystal => 'Magic Crystal';

  @override
  String get forge_material_demon_core => 'Demon Core';

  @override
  String get forge_material_shadow_essence => 'Shadow Essence';

  @override
  String get forge_material_spirit_herbs => 'Spirit Herbs';

  @override
  String get forge_material_pill_fragment => 'Pill Fragment';

  @override
  String get forge_material_technique_fragment => 'Technique Fragment';

  @override
  String get forge_material_spirit_stone_fragment => 'Spirit Stone Fragment';

  @override
  String get forge_material_elemental_essence => 'Elemental Essence';

  @override
  String get forge_material_soul_crystal => 'Soul Crystal';

  @override
  String get inventory_loading => 'Loading...';

  @override
  String get inventory_empty_title => 'No Materials';

  @override
  String get inventory_empty_hint => 'Obtain materials through combat!';

  @override
  String get inventory_recycle_title => 'Recycle Material';

  @override
  String technique_learn_button(int cost) {
    return 'Learn ($cost Cultivation Points)';
  }

  @override
  String technique_upgrade_button(int cost) {
    return 'Upgrade ($cost Cultivation Points)';
  }

  @override
  String get inventory_title => 'Inventory';

  @override
  String get inventory_tab_equipment => 'Equipment';

  @override
  String get inventory_tab_items => 'Items';

  @override
  String get inventory_tab_materials => 'Materials';

  @override
  String get inventory_equipped_label => 'Equipped';

  @override
  String get inventory_no_equipment => 'No Equipment';

  @override
  String get inventory_go_buy_equipment => 'Go buy equipment at the shop!';

  @override
  String get inventory_backpack_empty => 'Backpack is empty';

  @override
  String get inventory_go_buy_items => 'Go buy items at the shop!';

  @override
  String inventory_quantity(int count) {
    return 'Quantity: $count';
  }

  @override
  String get inventory_recycle => 'Recycle';

  @override
  String get inventory_owned_quantity => 'Owned';

  @override
  String get inventory_recycle_all => 'Recycle All';

  @override
  String inventory_recycle_success(int price) {
    return 'Recycled! Got $price Spirit Stones';
  }

  @override
  String get inventory_spirit_stone_currency_hint =>
      'Spirit Stones are currency and cannot be used directly';

  @override
  String get inventory_technique_scroll_hint =>
      'Technique scrolls must be used on the technique page';

  @override
  String inventory_crafting_material_hint(String name) {
    return '$name is a crafting material. Use it at the Pharmacy or Blacksmith';
  }

  @override
  String get forge_material_iron_ore => 'Iron Ore';

  @override
  String get forge_material_steel => 'Steel';

  @override
  String get map_area_beginner_forest => 'Beginner Forest';

  @override
  String get map_area_newbie_forest_name => 'Beginner Forest';

  @override
  String get map_area_newbie_forest_desc =>
      'A forest area suitable for beginners, with wild rabbits and forest wolves';

  @override
  String get map_area_dark_valley_name => 'Dark Valley';

  @override
  String get map_area_dark_valley_desc =>
      'A dangerous valley with powerful golems and spirits';

  @override
  String get map_area_ancient_ruins_name => 'Ancient Ruins';

  @override
  String get map_area_ancient_ruins_desc =>
      'Legendary ruins guarded by ancient dragons and demon lords';

  @override
  String get cultivation_realm_refinement_void => 'Refinement Void';

  @override
  String get cultivation_breakthrough_return => 'Breakthrough Return';

  @override
  String get technique_basic_breathing => 'Basic Breathing Technique';

  @override
  String get technique_basic_breathing_desc =>
      'The most basic cultivation method, improves cultivation efficiency';

  @override
  String get technique_basic_cultivation => 'Basic Cultivation Method';

  @override
  String get technique_basic_cultivation_desc =>
      'The most basic cultivation method, improves cultivation efficiency';

  @override
  String get technique_qi_gathering => 'Qi Gathering Art';

  @override
  String get technique_qi_gathering_desc =>
      'Gather spiritual energy from heaven and earth, greatly increases cultivation speed';

  @override
  String get technique_spirit_impact => 'Spirit Impact';

  @override
  String get technique_spirit_impact_desc =>
      'Condense spiritual power to attack';

  @override
  String get technique_spirit_strike => 'Spirit Strike';

  @override
  String get technique_spirit_strike_desc =>
      'Condense spiritual power for a powerful attack';

  @override
  String get technique_flame_burst => 'Flame Burst';

  @override
  String get technique_flame_burst_desc => 'Release a powerful flame explosion';

  @override
  String get technique_meditation => 'Meditation Art';

  @override
  String get technique_meditation_desc =>
      'Improve cultivation through soul meditation';

  @override
  String get technique_iron_body => 'Iron Body Technique';

  @override
  String get technique_iron_body_desc =>
      'Strengthen the body, increase defense and maximum health';

  @override
  String get equipment_rarity_bronze => '[Bronze]';

  @override
  String get equipment_rarity_common => 'Common';

  @override
  String get equipment_rarity_legendary => 'Legendary';

  @override
  String get equipment_iron_sword => 'Iron Sword';

  @override
  String get equipment_bronze_armor => 'Bronze Armor';

  @override
  String get equipment_combat_boots => 'Combat Boots';

  @override
  String get equipment_elemental_talisman => 'Elemental Talisman';

  @override
  String get map_area_name => 'Beginner Forest';

  @override
  String get map_enemies_label => 'Enemies:';

  @override
  String get map_nearest_enemy_label => 'Nearest Enemy:';

  @override
  String get equipment_quality_common => 'Common';

  @override
  String get equipment_quality_uncommon => 'Uncommon';

  @override
  String get equipment_quality_rare => 'Rare';

  @override
  String get equipment_quality_epic => 'Epic';

  @override
  String get equipment_quality_legendary => 'Legendary';

  @override
  String get equipment_type_weapon => 'Weapon';

  @override
  String get equipment_type_armor => 'Armor';

  @override
  String get equipment_type_shoes => 'Shoes';

  @override
  String get equipment_type_hat => 'Hat';

  @override
  String get equipment_type_gloves => 'Gloves';

  @override
  String get equipment_type_accessory => 'Accessory';

  @override
  String get character_creation_title => 'Immortal Cultivation';

  @override
  String get character_creation_subtitle => 'Name Your Character';

  @override
  String get character_creation_card_title => 'Create Character';

  @override
  String character_creation_account_label(String username) {
    return 'Account: $username';
  }

  @override
  String get character_creation_name_label => 'Character Name';

  @override
  String get character_creation_name_hint => 'Enter 2-12 characters';

  @override
  String get character_creation_button => 'Begin Cultivation';

  @override
  String get character_creation_hint =>
      'Character name cannot be changed after creation';

  @override
  String get character_creation_error_empty => 'Please enter a character name';

  @override
  String get character_creation_error_length =>
      'Character name must be 2-12 characters long';

  @override
  String get character_creation_error_failed =>
      'Character creation failed: Unable to connect to server';

  @override
  String achievement_reward_claimed(String rewards) {
    return '🎉 Achievement Rewards: $rewards';
  }

  @override
  String task_progress(String progress) {
    return 'Progress: $progress';
  }

  @override
  String item_usage_insufficient(String itemName) {
    return '❌ Insufficient $itemName';
  }

  @override
  String item_usage_title(String itemName) {
    return 'Use $itemName';
  }

  @override
  String item_usage_current_count(int count) {
    return 'Current: $count';
  }

  @override
  String item_usage_selected_count(int count) {
    return 'Use Amount: $count';
  }

  @override
  String get item_usage_effect_label => 'Effect';

  @override
  String get item_usage_button_cancel => 'Cancel';

  @override
  String get item_usage_button_confirm => 'Confirm';

  @override
  String item_usage_success(int count, String itemName) {
    return '✅ Successfully used $count $itemName';
  }

  @override
  String item_usage_failed(String itemName) {
    return '❌ Failed to use $itemName';
  }

  @override
  String item_effect_healing_pill(int amount) {
    return 'Restore $amount HP';
  }

  @override
  String item_effect_mana_pill(int amount) {
    return 'Restore $amount MP';
  }

  @override
  String item_effect_exp_pill(int amount) {
    return 'Gain $amount EXP';
  }

  @override
  String get item_effect_unknown => 'Unknown effect';

  @override
  String get technique_effect_label => 'Technique Effect';

  @override
  String get technique_effect_damage_multiplier => 'Damage Multiplier';

  @override
  String get technique_effect_defense_multiplier => 'Defense Multiplier';

  @override
  String get technique_effect_health_multiplier => 'Health Multiplier';

  @override
  String get technique_effect_mana_cost => 'Mana Cost';

  @override
  String get technique_effect_burn_damage => 'Burn Damage';

  @override
  String get technique_upgrade_progress => 'Upgrade Progress';

  @override
  String get technique_max_level => 'Max Level';

  @override
  String get shop_title => 'Cultivation Shop';

  @override
  String get shop_forge_tooltip => 'Forge';

  @override
  String get shop_tab_general => 'General Store';

  @override
  String get shop_tab_weapons => 'Weapons';

  @override
  String get shop_tab_techniques => 'Techniques';

  @override
  String get shop_tab_pills => 'Pills';

  @override
  String get shop_tab_treasures => 'Treasures';

  @override
  String get shop_closed => 'Shop Temporarily Closed';

  @override
  String get shop_empty => 'No items available\nPlease check back later';

  @override
  String shop_locked(String name) {
    return '$name Locked';
  }

  @override
  String shop_unlock_requirement(String realm) {
    return 'Requires $realm to unlock';
  }

  @override
  String shop_learn_success(String name) {
    return '📚 Successfully learned: $name';
  }

  @override
  String shop_current_spirit_stones(int count) {
    return 'Current Spirit Stones: $count';
  }

  @override
  String get shop_item_price_error => 'Item price error';

  @override
  String get shop_purchase_success_toast => 'Purchase successful!';

  @override
  String get character_creation_main_title => 'Immortal Cultivation';

  @override
  String get statistics_title => 'Statistics';

  @override
  String get statistics_tab_overview => 'Overview';

  @override
  String get statistics_tab_cultivation => 'Cultivation';

  @override
  String get statistics_tab_combat => 'Combat';

  @override
  String get statistics_tab_achievement => 'Achievements';

  @override
  String get statistics_no_data => 'No Data Available';

  @override
  String get statistics_character_info => 'Character Info';

  @override
  String get statistics_character_name => 'Name';

  @override
  String get statistics_current_realm => 'Current Realm';

  @override
  String get statistics_total_power => 'Total Power';

  @override
  String get statistics_spirit_stones => 'Spirit Stones';

  @override
  String get statistics_cultivation_points => 'Cultivation Points';

  @override
  String get statistics_attributes => 'Attributes';

  @override
  String get statistics_attack => 'Attack';

  @override
  String get statistics_defense => 'Defense';

  @override
  String get statistics_health => 'Health';

  @override
  String get statistics_mana => 'Mana';

  @override
  String get statistics_progress => 'Progress';

  @override
  String get statistics_realm_progress => 'Realm Progress';

  @override
  String get statistics_total_exp => 'Total EXP';

  @override
  String get statistics_current_exp => 'Current EXP';

  @override
  String get statistics_exp_needed => 'EXP Needed';

  @override
  String get statistics_achievement_stats => 'Achievement Stats';

  @override
  String get statistics_achievement_completion => 'Completion Rate';

  @override
  String get statistics_achievements_completed => 'Completed';

  @override
  String get statistics_rewards_available => 'Rewards Available';

  @override
  String get statistics_realm_cultivation => 'Realm Cultivation';

  @override
  String get statistics_current_layer => 'Current Layer';

  @override
  String statistics_layer_format(int current, int total) {
    return 'Layer $current / $total';
  }

  @override
  String get statistics_next_realm => 'Next Realm';

  @override
  String get statistics_layer_progress => 'Layer Progress';

  @override
  String get statistics_layer_exp => 'Layer EXP';

  @override
  String get statistics_overall_realm_progress => 'Overall Realm Progress';

  @override
  String get statistics_cultivation_efficiency => 'Cultivation Efficiency';

  @override
  String get statistics_exp_bonus => 'EXP Bonus';

  @override
  String get statistics_cultivation_speed => 'Cultivation Speed';

  @override
  String get statistics_health_regen => 'Health Regen';

  @override
  String get statistics_mana_regen => 'Mana Regen';

  @override
  String get statistics_technique_stats => 'Technique Stats';

  @override
  String get statistics_learned_techniques => 'Learned Techniques';

  @override
  String get statistics_total_cultivation_count => 'Total Cultivations';

  @override
  String get statistics_unknown_technique => 'Unknown Technique';

  @override
  String statistics_level_format(int level) {
    return 'Level $level';
  }

  @override
  String get statistics_realm_history => 'Realm History';

  @override
  String get statistics_current_badge => 'Current';

  @override
  String get statistics_combat_attributes => 'Combat Attributes';

  @override
  String get statistics_critical_rate => 'Critical Rate';

  @override
  String get statistics_critical_damage => 'Critical Damage';

  @override
  String get statistics_special_attributes => 'Special Attributes';

  @override
  String get statistics_skill_damage => 'Skill Damage';

  @override
  String get statistics_damage_reduction => 'Damage Reduction';

  @override
  String get statistics_dodge_rate => 'Dodge Rate';

  @override
  String get statistics_defense_bonus => 'Defense Bonus';

  @override
  String get statistics_health_bonus => 'Health Bonus';

  @override
  String get statistics_equipment_stats => 'Equipment Stats';

  @override
  String get statistics_equipped => 'Equipped';

  @override
  String get statistics_inventory_items => 'Inventory Items';

  @override
  String get statistics_equipment_disabled => 'Equipment System Disabled';

  @override
  String get statistics_achievement_overview => 'Achievement Overview';

  @override
  String get statistics_total_achievements => 'Total Achievements';

  @override
  String get statistics_completed => 'Completed';

  @override
  String get statistics_completion_rate => 'Completion Rate';

  @override
  String get statistics_claimable => 'Claimable';

  @override
  String get statistics_claimed => 'Claimed';

  @override
  String get statistics_total_count => 'Total';

  @override
  String get statistics_completion_degree => 'Completion';

  @override
  String get statistics_achievement_cultivation => 'Cultivation Achievements';

  @override
  String get statistics_achievement_combat => 'Combat Achievements';

  @override
  String get statistics_achievement_technique => 'Technique Achievements';

  @override
  String get statistics_achievement_equipment => 'Equipment Achievements';

  @override
  String get statistics_achievement_general => 'General Achievements';

  @override
  String get realm_mortal => 'Mortal';

  @override
  String get realm_qi_refining => 'Qi Refining';

  @override
  String get realm_foundation => 'Foundation Establishment';

  @override
  String get realm_golden_core => 'Golden Core';

  @override
  String get realm_nascent_soul => 'Nascent Soul';

  @override
  String get realm_spirit_transformation => 'Spirit Transformation';

  @override
  String get realm_void_refinement => 'Void Refinement';

  @override
  String get realm_unity => 'Unity';

  @override
  String get realm_mahayana => 'Mahayana';

  @override
  String get realm_tribulation => 'Tribulation Transcendence';

  @override
  String get realm_earth_immortal => 'Earth Immortal';

  @override
  String get realm_heaven_immortal => 'Heaven Immortal';

  @override
  String get realm_mystic_immortal => 'Mystic Immortal';

  @override
  String get realm_golden_immortal => 'Golden Immortal';

  @override
  String get realm_taiyi_golden_immortal => 'Taiyi Golden Immortal';

  @override
  String get realm_daluo_golden_immortal => 'Daluo Golden Immortal';

  @override
  String get realm_quasi_sage => 'Quasi-Sage';

  @override
  String get realm_hunyuan_daluo => 'Hunyuan Daluo Golden Immortal';

  @override
  String get realm_sage => 'Sage';

  @override
  String get realm_heavenly_dao_sage => 'Heavenly Dao Sage';

  @override
  String get realm_great_dao_sage => 'Great Dao Sage';

  @override
  String get realm_chaos_sovereign => 'Chaos Sovereign';

  @override
  String get realm_eternal_supreme => 'Eternal Supreme';

  @override
  String get realm_supreme_celestial => 'Supreme Celestial';

  @override
  String get realm_soul_formation => 'Soul Formation';

  @override
  String get realm_body_integration => 'Body Integration';

  @override
  String get realm_ascension => 'Ascension';

  @override
  String get realm_true_immortal => 'True Immortal';

  @override
  String get realm_taiyi_true_immortal => 'Taiyi True Immortal';

  @override
  String get realm_divine_monarch => 'Divine Monarch';

  @override
  String get realm_true_god => 'True God';

  @override
  String get realm_sovereign_god => 'Sovereign God';

  @override
  String get realm_supreme_god => 'Supreme God';

  @override
  String get realm_primordial_dao_ancestor => 'Primordial Dao Ancestor';

  @override
  String get realm_primeval_saint_sovereign => 'Primeval Saint Sovereign';

  @override
  String get realm_infinite_celestial_sovereign =>
      'Infinite Celestial Sovereign';

  @override
  String get realm_eternal_sovereign => 'Eternal Sovereign';

  @override
  String get realm_stage_mortal => 'Mortal';

  @override
  String get realm_stage_cultivator => 'Cultivator';

  @override
  String get realm_stage_immortal => 'Immortal';

  @override
  String get realm_stage_deity => 'Deity';

  @override
  String get realm_layer_early => 'Early';

  @override
  String get realm_layer_middle => 'Middle';

  @override
  String get realm_layer_late => 'Late';

  @override
  String get realm_layer_layer => 'Layer';

  @override
  String get realm_layer_heaven => 'Heaven';

  @override
  String get material_beast_hide => 'Beast Hide';

  @override
  String get material_beast_bone => 'Beast Bone';

  @override
  String get material_beast_fang => 'Beast Fang';

  @override
  String get material_beast_blood => 'Beast Blood Essence';

  @override
  String get material_beast_core => 'Beast Core';

  @override
  String get material_magic_crystal => 'Magic Crystal';

  @override
  String get material_magic_essence => 'Magic Essence';

  @override
  String get material_demon_horn => 'Demon Horn';

  @override
  String get material_iron_ore => 'Iron Ore';

  @override
  String get material_copper_ore => 'Copper Ore';

  @override
  String get material_silver_ore => 'Silver Ore';

  @override
  String get material_gold_ore => 'Gold Ore';

  @override
  String get material_mithril_ore => 'Mithril Ore';

  @override
  String get material_adamantite_ore => 'Adamantite Ore';

  @override
  String get material_spirit_wood => 'Spirit Wood';

  @override
  String get material_spirit_stone_fragment => 'Spirit Stone Fragment';

  @override
  String get material_jade_essence => 'Jade Essence';

  @override
  String get material_phoenix_feather => 'Phoenix Feather';

  @override
  String get material_dragon_scale => 'Dragon Scale';

  @override
  String get material_spirit_herb => 'Spirit Herb';

  @override
  String get material_ginseng => 'Ginseng';

  @override
  String get material_lingzhi => 'Lingzhi Mushroom';

  @override
  String get equipment_steel_sword => 'Steel Sword';

  @override
  String get equipment_spirit_sword => 'Spirit Sword';

  @override
  String get equipment_leather_armor => 'Leather Armor';

  @override
  String get equipment_iron_armor => 'Iron Armor';

  @override
  String get equipment_steel_armor => 'Steel Armor';

  @override
  String get equipment_jade_pendant => 'Jade Pendant';

  @override
  String get equipment_spirit_ring => 'Spirit Ring';

  @override
  String get item_healing_pill => 'Healing Pill';

  @override
  String get item_mana_pill => 'Mana Pill';

  @override
  String get item_exp_pill => 'Experience Pill';

  @override
  String get item_spirit_stone => 'Spirit Stone';

  @override
  String get item_basic_manual => 'Basic Cultivation Manual';

  @override
  String get equipment_wooden_sword => 'Wooden Sword';

  @override
  String get equipment_wooden_sword_desc =>
      'Ordinary wooden longsword, suitable for beginners';

  @override
  String get equipment_iron_sword_desc =>
      'Sharp iron longsword, more durable than wooden sword';

  @override
  String get equipment_cloth_armor => 'Cloth Armor';

  @override
  String get equipment_cloth_armor_desc =>
      'Simple cloth armor, provides basic protection';

  @override
  String get equipment_leather_armor_desc => 'Leather armor, light and durable';

  @override
  String get equipment_steel_armor_desc =>
      'Sturdy steel armor, provides good protection';

  @override
  String get equipment_steel_sword_desc =>
      'High-quality steel sword with excellent sharpness';

  @override
  String get equipment_spirit_sword_desc =>
      'Sword imbued with spiritual energy';

  @override
  String get equipment_jade_pendant_desc =>
      'Jade pendant that enhances spiritual power';

  @override
  String get equipment_spirit_ring_desc => 'Ring containing spiritual energy';

  @override
  String get shop_item_equipped => 'Equipped';

  @override
  String get shop_item_buy => 'Buy';

  @override
  String shop_purchase_success(String itemName) {
    return '✅ Successfully purchased $itemName';
  }

  @override
  String shop_insufficient_currency(String currency) {
    return '❌ Insufficient $currency';
  }

  @override
  String get equipment_attack_bonus => 'Attack';

  @override
  String get equipment_defense_bonus => 'Defense';

  @override
  String get equipment_durability => 'Durability';

  @override
  String get task_type_daily => 'Daily';

  @override
  String get task_type_main => 'Main Quest';

  @override
  String get task_type_weekly => 'Weekly';

  @override
  String get task_type_completed => 'Completed';

  @override
  String get task_empty_message => 'No tasks completed yet\nKeep cultivating!';

  @override
  String get task_progress_label => 'Progress';

  @override
  String get task_claim_reward => 'Claim Reward';

  @override
  String get task_status_completed => 'Completed';

  @override
  String get task_generate_ai => 'Generate Task';

  @override
  String get enemy_wild_rabbit => 'Wild Rabbit';

  @override
  String get enemy_wild_rabbit_desc =>
      'A common small animal in the forest, weak but agile';

  @override
  String get enemy_forest_wolf => 'Forest Wolf';

  @override
  String get enemy_forest_wolf_desc =>
      'Fierce pack leader with sharp claws and fangs';

  @override
  String get enemy_shadow_cat => 'Shadow Cat';

  @override
  String get enemy_shadow_cat_desc =>
      'Mysterious shadow creature skilled in stealth and ambush';

  @override
  String get enemy_swamp_crocodile => 'Swamp Crocodile';

  @override
  String get enemy_swamp_crocodile_desc =>
      'Fierce swamp predator with powerful bite and thick scales';

  @override
  String get enemy_iron_golem => 'Iron Golem';

  @override
  String get enemy_iron_golem_desc =>
      'Battle construct forged from refined iron with incredible defense';

  @override
  String get enemy_fire_spirit => 'Fire Spirit';

  @override
  String get enemy_fire_spirit_desc =>
      'Spirit formed from pure flames, attacks inflict burning';

  @override
  String get enemy_rogue_cultivator => 'Rogue Cultivator';

  @override
  String get enemy_rogue_cultivator_desc =>
      'Cultivator who strayed from the path, uses evil techniques';

  @override
  String get enemy_ancient_dragon => 'Ancient Dragon';

  @override
  String get enemy_ancient_dragon_desc =>
      'Legendary creature of immense power capable of destruction';

  @override
  String get enemy_demon_lord => 'Demon Lord';

  @override
  String get enemy_demon_lord_desc =>
      'Powerful being from the demon realm wielding dark forces';

  @override
  String get enemy_type_beast => 'Beast';

  @override
  String get enemy_type_demon => 'Demon';

  @override
  String get enemy_type_cultivator => 'Cultivator';

  @override
  String get enemy_type_spirit => 'Spirit';

  @override
  String get achievement_first_breakthrough => 'First Steps';

  @override
  String get achievement_first_breakthrough_desc =>
      'Break through to Qi Refining stage';

  @override
  String get achievement_foundation_builder => 'Foundation Builder';

  @override
  String get achievement_foundation_builder_desc =>
      'Break through to Foundation Establishment';

  @override
  String get achievement_golden_core => 'Golden Core';

  @override
  String get achievement_golden_core_desc =>
      'Form Golden Core and enter Golden Core stage';

  @override
  String get achievement_nascent_soul => 'Nascent Soul';

  @override
  String get achievement_nascent_soul_desc =>
      'Nascent Soul emerges, transcending mortality';

  @override
  String get achievement_spirit_transformation => 'Spirit Transformation';

  @override
  String get achievement_spirit_transformation_desc =>
      'Break through to Spirit Transformation stage';

  @override
  String get achievement_void_refinement => 'Void Refinement';

  @override
  String get achievement_void_refinement_desc =>
      'Break through to Void Refinement, transcend the mundane';

  @override
  String get achievement_immortal_ascension => 'Immortal Ascension';

  @override
  String get achievement_immortal_ascension_desc =>
      'Ascend to Immortal stage, become a true immortal';

  @override
  String get achievement_layer_10 => 'Ten Layers Realm';

  @override
  String get achievement_layer_10_desc => 'Reach the 10th layer in any realm';

  @override
  String get achievement_total_layers_50 => 'Fifty Layers Cultivation';

  @override
  String get achievement_total_layers_50_desc =>
      'Break through 50 minor realms in total';

  @override
  String get achievement_total_layers_100 => 'Hundred Layers Cultivation';

  @override
  String get achievement_total_layers_100_desc =>
      'Break through 100 minor realms in total';

  @override
  String get achievement_cultivate_100 => 'Diligent Practice';

  @override
  String get achievement_cultivate_100_desc => 'Cultivate 100 times in total';

  @override
  String get achievement_cultivate_1000 => 'Cultivation Expert';

  @override
  String get achievement_cultivate_1000_desc => 'Cultivate 1000 times in total';

  @override
  String get achievement_cultivate_10000 => 'Cultivation Master';

  @override
  String get achievement_cultivate_10000_desc =>
      'Cultivate 10000 times in total';

  @override
  String get achievement_first_technique => 'Technique Initiate';

  @override
  String get achievement_first_technique_desc => 'Learn your first technique';

  @override
  String get achievement_technique_collector => 'Technique Collector';

  @override
  String get achievement_technique_collector_desc =>
      'Learn 3 different techniques';

  @override
  String get achievement_technique_master => 'Technique Master';

  @override
  String get achievement_technique_master_desc =>
      'Learn 5 different techniques';

  @override
  String get achievement_first_equipment => 'First Equipment';

  @override
  String get achievement_first_equipment_desc =>
      'Obtain your first piece of equipment';

  @override
  String get achievement_equipment_collector => 'Equipment Collector';

  @override
  String get achievement_equipment_collector_desc =>
      'Own 10 pieces of equipment';

  @override
  String get achievement_equipment_hoarder => 'Equipment Hoarder';

  @override
  String get achievement_equipment_hoarder_desc => 'Own 50 pieces of equipment';

  @override
  String get achievement_spirit_stones_1000 => 'Small Fortune';

  @override
  String get achievement_spirit_stones_1000_desc =>
      'Accumulate 1000 spirit stones';

  @override
  String get achievement_spirit_stones_10000 => 'Spirit Stone Tycoon';

  @override
  String get achievement_spirit_stones_10000_desc =>
      'Accumulate 10000 spirit stones';

  @override
  String get achievement_spirit_stones_100000 => 'Wealthy Magnate';

  @override
  String get achievement_spirit_stones_100000_desc =>
      'Accumulate 100000 spirit stones';

  @override
  String get achievement_shop_purchase_10 => 'Shopping Novice';

  @override
  String get achievement_shop_purchase_10_desc =>
      'Purchase items from the shop 10 times';

  @override
  String get achievement_shop_purchase_100 => 'Shopping Expert';

  @override
  String get achievement_shop_purchase_100_desc =>
      'Purchase items from the shop 100 times';

  @override
  String get achievement_item_user_50 => 'Item User';

  @override
  String get achievement_item_user_50_desc => 'Use items 50 times';

  @override
  String get achievement_item_user_500 => 'Item Master';

  @override
  String get achievement_item_user_500_desc => 'Use items 500 times';

  @override
  String get achievement_type_cultivation => 'Cultivation';

  @override
  String get achievement_type_combat => 'Combat';

  @override
  String get achievement_type_equipment => 'Equipment';

  @override
  String get achievement_type_technique => 'Technique';

  @override
  String get achievement_type_general => 'General';

  @override
  String get skill_thunder_breath => 'Thunder Breath';

  @override
  String get skill_thunder_breath_desc =>
      'Gather spiritual energy to boost attack and attack speed';

  @override
  String get skill_spirit_strike => 'Spirit Strike';

  @override
  String get skill_spirit_strike_desc =>
      'Condense spiritual power for a powerful attack, dealing 150% damage';

  @override
  String get skill_flame_burst => 'Flame Burst';

  @override
  String get skill_flame_burst_desc =>
      'Release a powerful flame attack, dealing 300% damage and burning enemies';

  @override
  String get skill_meditation => 'Meditation';

  @override
  String get skill_meditation_desc =>
      'Quickly restore 50% health through meditation';

  @override
  String get skill_iron_body => 'Iron Body';

  @override
  String get skill_iron_body_desc =>
      'Strengthen the body, increase 200% defense and 50% max health';

  @override
  String get skill_element_thunder => 'Thunder';

  @override
  String get skill_element_spirit => 'Spirit';

  @override
  String get skill_element_fire => 'Fire';

  @override
  String get skill_element_heal => 'Heal';

  @override
  String get skill_element_metal => 'Metal';

  @override
  String get skill_type_attack => 'Attack';

  @override
  String get skill_type_buff => 'Buff';

  @override
  String get skill_type_heal => 'Heal';

  @override
  String get shop_item_cannot_afford => 'Can\'t Afford';

  @override
  String get shop_technique_learn_fail =>
      'Failed to learn technique: You may have already learned it';

  @override
  String get shop_technique_data_error => 'Technique data error';

  @override
  String get task_daily_all_complete =>
      'All daily tasks completed!\nCome back tomorrow';

  @override
  String get task_main_all_complete =>
      'All main quests completed!\nCongratulations on completing your cultivation journey';

  @override
  String get task_weekly_all_complete =>
      'All weekly tasks completed!\nCome back next week';

  @override
  String get task_achievement_all_complete =>
      'All achievement tasks completed!\nYou are a true cultivation genius';

  @override
  String get language_chinese_simplified => 'Chinese (Simplified)';

  @override
  String get language_toggle_zh => '中文';

  @override
  String get language_toggle_en => 'EN';

  @override
  String get equipment_rarity_uncommon => 'Uncommon';

  @override
  String get equipment_rarity_rare => 'Rare';

  @override
  String get equipment_rarity_epic => 'Epic';

  @override
  String get equipment_rarity_mythic => 'Mythic';

  @override
  String get equipment_stat_attack => 'Attack';

  @override
  String get equipment_stat_defense => 'Defense';

  @override
  String get equipment_stat_durability => 'Durability';

  @override
  String get equipment_stat_heal_amount => 'Heal Amount';

  @override
  String get equipment_stat_mana_amount => 'Mana Amount';

  @override
  String get equipment_stat_exp_amount => 'Experience';

  @override
  String get equipment_stat_exp_bonus => 'Exp Bonus';

  @override
  String get equipment_stat_attack_bonus => 'Attack Bonus';

  @override
  String shop_purchase_dialog_title(String itemName) {
    return 'Purchase $itemName';
  }

  @override
  String shop_purchase_quantity(int count) {
    return 'Quantity: $count';
  }

  @override
  String shop_total_cost(int cost) {
    return 'Total Cost: $cost Spirit Stones';
  }

  @override
  String get shop_confirm_purchase => 'Confirm Purchase';

  @override
  String get shop_insufficient_spirit_stones => 'Insufficient Spirit Stones';

  @override
  String get button_cancel => 'Cancel';

  @override
  String get button_confirm => 'Confirm';

  @override
  String get task_generate_ai_button => 'Generate Task';

  @override
  String get task_ai_generated_title => 'Tasks Generated Successfully!';

  @override
  String get task_ai_generated_message =>
      '3 personalized tasks have been generated for you. Go complete them!';

  @override
  String get common_unknown => 'Unknown';

  @override
  String get boss_room_world_boss_1 => 'Ancient Demon Dragon';

  @override
  String get task_center_title => 'Task Center';

  @override
  String get task_generate_ai_tooltip => 'Generate AI Tasks';

  @override
  String task_time_remaining(int hours, int minutes) {
    return 'Time left: ${hours}h ${minutes}m';
  }

  @override
  String get task_reward_spirit_stones => 'Spirit Stones';

  @override
  String get task_reward_experience => 'Experience';

  @override
  String get task_reward_cultivation_points => 'Cultivation Points';

  @override
  String get task_reward_equipment => 'Equipment';

  @override
  String get task_reward_technique => 'Technique';

  @override
  String get task_reward_separator => ', ';

  @override
  String task_reward_amount(int amount, String reward) {
    return '$amount $reward';
  }

  @override
  String task_reward_item(String type, String item) {
    return '$type: $item';
  }

  @override
  String task_reward_notification(String task, String rewards) {
    return '$task: $rewards';
  }

  @override
  String get task_ai_generator_title => 'AI Task Generator';

  @override
  String get task_ai_generator_description =>
      'Use AI to generate personalized cultivation tasks for you';

  @override
  String get task_ai_generator_bullet_difficulty =>
      '- Tailors difficulty to your cultivation realm';

  @override
  String get task_ai_generator_bullet_type =>
      '- Recommends suitable task types intelligently';

  @override
  String get task_ai_generator_bullet_rewards =>
      '- Dynamically adjusts rewards and time limits';

  @override
  String get task_name_daily_cultivation_10 => 'Daily Cultivation';

  @override
  String get task_desc_daily_cultivation_10 => 'Cultivate 10 times today';

  @override
  String get task_name_daily_cultivation_30 => 'Diligent Practice';

  @override
  String get task_desc_daily_cultivation_30 => 'Cultivate 30 times today';

  @override
  String get task_name_daily_cultivation_50 => 'Hard Training';

  @override
  String get task_desc_daily_cultivation_50 => 'Cultivate 50 times today';

  @override
  String get task_name_daily_shop_1 => 'Daily Shopping';

  @override
  String get task_desc_daily_shop_1 => 'Buy from shop 1 time today';
}
