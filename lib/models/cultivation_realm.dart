import 'package:json_annotation/json_annotation.dart';

part 'cultivation_realm.g.dart';

/// 修仙境界数据模型（含层数系统）
@JsonSerializable()
class CultivationRealm {
  final String name;           // 境界名称
  final int level;             // 境界等级
  final int layers;            // 该境界的层数
  final int maxExp;            // 突破到下一境界需要的经验
  final int expPerLayer;       // 每层需要的经验
  final String description;    // 境界描述
  final String stage;          // 所属阶段（凡人/修士/仙人/神灵）
  final Map<String, double> attributeMultipliers;  // 属性倍率

  const CultivationRealm({
    required this.name,
    required this.level,
    required this.layers,
    required this.maxExp,
    required this.expPerLayer,
    required this.description,
    required this.stage,
    required this.attributeMultipliers,
  });

  factory CultivationRealm.fromJson(Map<String, dynamic> json) =>
      _$CultivationRealmFromJson(json);

  Map<String, dynamic> toJson() => _$CultivationRealmToJson(this);

  /// 获取层数名称（如"练气三层"、"金丹初期"）
  String getLayerName(int currentLayer) {
    if (layers == 1) return name;

    // 3层境界用初期/中期/后期
    if (layers == 3) {
      if (currentLayer == 1) return '$name Early';
      if (currentLayer == 2) return '$name Middle';
      return '$name Late';
    }

    // 5层以上用"X层"或"X重天"
    if (level >= 10) {
      // 仙人阶段用"重天"
      return '$name ${_numberToEnglish(currentLayer)} Heaven';
    } else if (layers >= 6) {
      // 修士阶段用"X层"
      return '$name ${_numberToEnglish(currentLayer)} Layer';
    } else {
      // 其他用"初期/X层"
      return '$name ${_numberToEnglish(currentLayer)} Layer';
    }
  }

  /// 数字转英文
  String _numberToEnglish(int num) {
    const english = ['', 'First', 'Second', 'Third', 'Fourth', 'Fifth', 'Sixth', 'Seventh', 'Eighth', 'Ninth', 'Tenth',
                     'Eleventh', 'Twelfth', 'Thirteenth', 'Fourteenth', 'Fifteenth', 'Sixteenth', 'Seventeenth', 'Eighteenth', 'Nineteenth', 'Twentieth'];
    if (num <= 20) return english[num];
    return '${num}th';
  }

  /// 完整的境界体系（24境界177层）
  static const List<CultivationRealm> realms = [
    // ========== 凡人阶段 (0-5级, 38层) ==========
    CultivationRealm(
      name: 'Mortal',
      level: 0,
      layers: 1,
      maxExp: 100,
      expPerLayer: 100,
      description: 'An ordinary person who has not yet stepped onto the path of cultivation',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 1.0,
        'defense': 1.0,
        'health': 1.0,
        'mana': 1.0,
      },
    ),
    CultivationRealm(
      name: 'Qi Refining',
      level: 1,
      layers: 10,
      maxExp: 5000,
      expPerLayer: 500,
      description: 'First step into cultivation, beginning to sense the spiritual energy of heaven and earth',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 1.5,
        'defense': 1.3,
        'health': 1.4,
        'mana': 2.0,
      },
    ),
    CultivationRealm(
      name: 'Foundation Establishment',
      level: 2,
      layers: 9,
      maxExp: 18000,
      expPerLayer: 2000,
      description: 'Building the foundation of cultivation, strength greatly increases',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 2.5,
        'defense': 2.0,
        'health': 2.2,
        'mana': 3.5,
      },
    ),
    CultivationRealm(
      name: 'Golden Core',
      level: 3,
      layers: 9,
      maxExp: 72000,
      expPerLayer: 8000,
      description: 'Condensing the golden core, stepping into the middle stage of cultivation',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 4.0,
        'defense': 3.5,
        'health': 3.8,
        'mana': 6.0,
      },
    ),
    CultivationRealm(
      name: 'Nascent Soul',
      level: 4,
      layers: 6,
      maxExp: 180000,
      expPerLayer: 30000,
      description: 'Nascent soul emerges, divine powers manifest',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 7.0,
        'defense': 6.0,
        'health': 6.5,
        'mana': 10.0,
      },
    ),
    CultivationRealm(
      name: 'Soul Formation',
      level: 5,
      layers: 3,
      maxExp: 300000,
      expPerLayer: 100000,
      description: 'Transforming the soul to mystical heights, already a regional powerhouse',
      stage: 'Mortal',
      attributeMultipliers: {
        'attack': 12.0,
        'defense': 10.0,
        'health': 11.0,
        'mana': 18.0,
      },
    ),

    // ========== 修士阶段 (6-9级, 15层) ==========
    CultivationRealm(
      name: 'Void Refinement',
      level: 6,
      layers: 6,
      maxExp: 1800000,
      expPerLayer: 300000,
      description: 'Refining the void and merging with the Dao, transcending the mortal world',
      stage: 'Cultivator',
      attributeMultipliers: {
        'attack': 20.0,
        'defense': 16.0,
        'health': 18.0,
        'mana': 30.0,
      },
    ),
    CultivationRealm(
      name: 'Body Integration',
      level: 7,
      layers: 5,
      maxExp: 4000000,
      expPerLayer: 800000,
      description: 'Integrating with the great Dao, achieving unity of heaven and man',
      stage: 'Cultivator',
      attributeMultipliers: {
        'attack': 35.0,
        'defense': 28.0,
        'health': 32.0,
        'mana': 50.0,
      },
    ),
    CultivationRealm(
      name: 'Mahayana',
      level: 8,
      layers: 3,
      maxExp: 6000000,
      expPerLayer: 2000000,
      description: 'Mahayana realm, approaching the immortal path',
      stage: 'Cultivator',
      attributeMultipliers: {
        'attack': 60.0,
        'defense': 48.0,
        'health': 55.0,
        'mana': 85.0,
      },
    ),
    CultivationRealm(
      name: 'Tribulation Transcendence',
      level: 9,
      layers: 1,
      maxExp: 5000000,
      expPerLayer: 5000000,
      description: 'Transcending tribulation to become immortal, a matter of life and death',
      stage: 'Cultivator',
      attributeMultipliers: {
        'attack': 100.0,
        'defense': 80.0,
        'health': 90.0,
        'mana': 140.0,
      },
    ),

    // ========== 仙人阶段 (10-15级, 52层) ==========
    CultivationRealm(
      name: 'Ascension',
      level: 10,
      layers: 1,
      maxExp: 12000000,
      expPerLayer: 12000000,
      description: 'Ascending to the immortal realm, stepping onto the immortal path',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 170.0,
        'defense': 135.0,
        'health': 155.0,
        'mana': 240.0,
      },
    ),
    CultivationRealm(
      name: 'True Immortal',
      level: 11,
      layers: 5,
      maxExp: 150000000,
      expPerLayer: 30000000,
      description: 'A true immortal, wielding immortal arts',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 280.0,
        'defense': 220.0,
        'health': 250.0,
        'mana': 400.0,
      },
    ),
    CultivationRealm(
      name: 'Mystic Immortal',
      level: 12,
      layers: 7,
      maxExp: 490000000,
      expPerLayer: 70000000,
      description: 'Mystical immortal realm, boundless divine powers',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 450.0,
        'defense': 360.0,
        'health': 410.0,
        'mana': 650.0,
      },
    ),
    CultivationRealm(
      name: 'Golden Immortal',
      level: 13,
      layers: 9,
      maxExp: 1350000000,
      expPerLayer: 150000000,
      description: 'Golden immortal, imperishable through myriad tribulations',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 720.0,
        'defense': 580.0,
        'health': 660.0,
        'mana': 1050.0,
      },
    ),
    CultivationRealm(
      name: 'Taiyi True Immortal',
      level: 14,
      layers: 12,
      maxExp: 4200000000,
      expPerLayer: 350000000,
      description: 'Taiyi realm, transcending the cycle of reincarnation',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 1200.0,
        'defense': 950.0,
        'health': 1100.0,
        'mana': 1700.0,
      },
    ),
    CultivationRealm(
      name: 'Daluo Golden Immortal',
      level: 15,
      layers: 18,
      maxExp: 14400000000,
      expPerLayer: 800000000,
      description: 'Daluo celestial immortal, leaping beyond the three realms',
      stage: 'Immortal',
      attributeMultipliers: {
        'attack': 2000.0,
        'defense': 1600.0,
        'health': 1800.0,
        'mana': 2800.0,
      },
    ),

    // ========== 神灵阶段 (16-23级, 72层) ==========
    CultivationRealm(
      name: 'Divine Monarch',
      level: 16,
      layers: 3,
      maxExp: 5400000000,
      expPerLayer: 1800000000,
      description: 'Divine monarch, ruling over a domain',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 3300.0,
        'defense': 2650.0,
        'health': 3000.0,
        'mana': 4600.0,
      },
    ),
    CultivationRealm(
      name: 'True God',
      level: 17,
      layers: 5,
      maxExp: 20000000000,
      expPerLayer: 4000000000,
      description: 'True deity, creating laws of existence',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 5500.0,
        'defense': 4400.0,
        'health': 5000.0,
        'mana': 7500.0,
      },
    ),
    CultivationRealm(
      name: 'Sovereign God',
      level: 18,
      layers: 7,
      maxExp: 63000000000,
      expPerLayer: 9000000000,
      description: 'Sovereign of the divine realm, shaking all heavens',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 9000.0,
        'defense': 7200.0,
        'health': 8200.0,
        'mana': 12500.0,
      },
    ),
    CultivationRealm(
      name: 'Supreme God',
      level: 19,
      layers: 9,
      maxExp: 180000000000,
      expPerLayer: 20000000000,
      description: 'Supreme and unmatched, god among gods',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 15000.0,
        'defense': 12000.0,
        'health': 13500.0,
        'mana': 20000.0,
      },
    ),
    CultivationRealm(
      name: 'Primordial Dao Ancestor',
      level: 20,
      layers: 12,
      maxExp: 540000000000,
      expPerLayer: 45000000000,
      description: 'Primordial unity, ancestor of the Dao',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 25000.0,
        'defense': 20000.0,
        'health': 22500.0,
        'mana': 33000.0,
      },
    ),
    CultivationRealm(
      name: 'Primeval Saint Sovereign',
      level: 21,
      layers: 15,
      maxExp: 1500000000000,
      expPerLayer: 100000000000,
      description: 'Beginning of primeval times, sovereign of the sacred path',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 40000.0,
        'defense': 32000.0,
        'health': 36000.0,
        'mana': 55000.0,
      },
    ),
    CultivationRealm(
      name: 'Infinite Celestial Sovereign',
      level: 22,
      layers: 20,
      maxExp: 4400000000000,
      expPerLayer: 220000000000,
      description: 'Infinite realm, sovereign of the heavenly Dao',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 65000.0,
        'defense': 52000.0,
        'health': 58500.0,
        'mana': 90000.0,
      },
    ),
    CultivationRealm(
      name: 'Eternal Sovereign',
      level: 23,
      layers: 1,
      maxExp: 500000000000,
      expPerLayer: 500000000000,
      description: 'Eternally imperishable, sovereign of all things, the ultimate end of the cultivation path',
      stage: 'Deity',
      attributeMultipliers: {
        'attack': 100000.0,
        'defense': 80000.0,
        'health': 90000.0,
        'mana': 150000.0,
      },
    ),
  ];

  /// 根据等级获取境界
  static CultivationRealm getRealmByLevel(int level) {
    if (level < 0) return realms.first;
    if (level >= realms.length) return realms.last;
    return realms.firstWhere(
      (realm) => realm.level == level,
      orElse: () => realms.first,
    );
  }

  /// 获取总层数（用于统计）
  static int get totalLayers {
    return realms.fold(0, (sum, realm) => sum + realm.layers);
  }

  /// 根据阶段获取境界列表
  static List<CultivationRealm> getRealmsByStage(String stage) {
    return realms.where((realm) => realm.stage == stage).toList();
  }
}
