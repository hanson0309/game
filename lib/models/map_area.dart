import 'package:json_annotation/json_annotation.dart';
import '../l10n/app_localizations.dart';

part 'map_area.g.dart';

@JsonSerializable()
class MapArea {
  final String id;
  final String name;
  final String description;
  final double width;
  final double height;
  final int minLevel;
  final int maxLevel;
  final List<String> enemyTypes;
  final Map<String, double> spawnRates;
  final int maxEnemies;
  final double spawnInterval;

  const MapArea({
    required this.id,
    required this.name,
    required this.description,
    required this.width,
    required this.height,
    required this.minLevel,
    required this.maxLevel,
    required this.enemyTypes,
    required this.spawnRates,
    required this.maxEnemies,
    required this.spawnInterval,
  });

  factory MapArea.fromJson(Map<String, dynamic> json) => _$MapAreaFromJson(json);
  Map<String, dynamic> toJson() => _$MapAreaToJson(this);

  static const List<MapArea> availableAreas = [
    MapArea(
      id: 'newbie_forest',
      name: 'Beginner Forest',
      description: 'A forest area suitable for beginners',
      width: 1536,
      height: 1024,
      minLevel: 0,
      maxLevel: 1,
      enemyTypes: ['wild_rabbit', 'forest_wolf', 'shadow_cat'],
      spawnRates: {
        'wild_rabbit': 0.5,
        'forest_wolf': 0.3,
        'shadow_cat': 0.2,
      },
      maxEnemies: 15,
      spawnInterval: 2.0,
    ),
    MapArea(
      id: 'dark_valley',
      name: 'Dark Valley',
      description: 'A dangerous valley with powerful golems and spirits',
      width: 1536,
      height: 1024,
      minLevel: 2,
      maxLevel: 2,
      enemyTypes: ['iron_golem', 'fire_spirit', 'rogue_cultivator'],
      spawnRates: {
        'iron_golem': 0.4,
        'fire_spirit': 0.3,
        'rogue_cultivator': 0.3,
      },
      maxEnemies: 6,
      spawnInterval: 8.0,
    ),
    MapArea(
      id: 'ancient_ruins',
      name: 'Ancient Ruins',
      description: 'Legendary ruins guarded by ancient dragons and demon lords',
      width: 1536,
      height: 1024,
      minLevel: 3,
      maxLevel: 4,
      enemyTypes: ['ancient_dragon', 'demon_lord'],
      spawnRates: {
        'ancient_dragon': 0.6,
        'demon_lord': 0.4,
      },
      maxEnemies: 4,
      spawnInterval: 15.0,
    ),
  ];

  static MapArea? getAreaById(String id) {
    try {
      return availableAreas.firstWhere((area) => area.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<MapArea> getAvailableAreas(int playerLevel) {
    return availableAreas.where((area) {
      return playerLevel >= area.minLevel;
    }).toList();
  }
}

extension MapAreaLocalization on MapArea {
  String getLocalizedName(AppLocalizations l10n) {
    switch (id) {
      case 'newbie_forest': return l10n.map_area_newbie_forest_name;
      case 'dark_valley': return l10n.map_area_dark_valley_name;
      case 'ancient_ruins': return l10n.map_area_ancient_ruins_name;
      default: return name;
    }
  }

  String getLocalizedDescription(AppLocalizations l10n) {
    switch (id) {
      case 'newbie_forest': return l10n.map_area_newbie_forest_desc;
      case 'dark_valley': return l10n.map_area_dark_valley_desc;
      case 'ancient_ruins': return l10n.map_area_ancient_ruins_desc;
      default: return description;
    }
  }
}
