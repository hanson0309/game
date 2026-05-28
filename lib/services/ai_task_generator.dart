import 'dart:math';
import '../models/task.dart';
import '../models/player.dart';

class AITaskGenerator {
  static final Random _random = Random();
  
  // Task template database
  static const List<Map<String, dynamic>> _taskTemplates = [
    // Cultivation task templates
    {
      'category': 'cultivation',
      'names': [
        'Enlightenment Meditation', 'Qi Refinement', 'Breath Cultivation', 'Quiet Meditation', 'Dao Comprehension',
        'True Essence Cultivation', 'Spirit Qi Condensation', 'Breakthrough Bottleneck', 'Marrow Cleansing', 'Body Tempering'
      ],
      'descriptions': [
        'Improve your cultivation realm through focused practice',
        'Comprehend heaven and earth spiritual energy, refine internal true essence',
        'Meditate quietly to understand the mysteries of the cultivation path',
        'Break through current realm limitations through continuous cultivation',
        'Refine heaven and earth spiritual energy to strengthen your foundation'
      ],
      'conditions': ['cultivation_count'],
      'rewards': ['spiritStones', 'experience']
    },

    // Battle task templates
    {
      'category': 'battle',
      'names': [
        'Conquer All Directions', 'Mortal Trials', 'Slay Demons', 'Trial Path', 'Martial Contest',
        'Bloody Battlefield', 'Subdue Demons', 'Roam the World', 'Challenge the Strong', 'Hone Combat Skills'
      ],
      'descriptions': [
        'Hone your martial skills and willpower through combat',
        'Seek breakthroughs in battle, improve combat experience',
        'Fight powerful enemies to verify your cultivation results',
        'Perfect your martial path through continuous combat',
        'Comprehend higher levels of martial arts in life-and-death struggles'
      ],
      'conditions': ['battle_count'],
      'rewards': ['spiritStones', 'experience']
    },

    // Exploration task templates
    {
      'category': 'exploration',
      'names': [
        'Treasure Hunt', 'Cave Exploration', 'Secret Realm Search', 'Ruins Archaeology', 'Seek Fortune',
        'Mountain Travel', 'Ancient Site Search', 'Treasure Hunter', 'Secret Discovery', 'Serendipity'
      ],
      'descriptions': [
        'Explore unknown secret realms to find precious cultivation resources',
        'Delve into ancient caves to uncover treasures left by predecessors',
        'Travel famous mountains and rivers to find cultivation opportunities',
        'Explore ancient ruins to obtain lost cultivation secrets',
        'Encounter fortuitous events during exploration for unexpected gains'
      ],
      'conditions': ['exploration_count'],
      'rewards': ['spiritStones', 'equipment', 'technique']
    },

    // Growth task templates
    {
      'category': 'growth',
      'names': [
        'Realm Advancement', 'Power Growth', 'Cultivation Progress', 'Ability Awakening', 'Potential Development',
        'Talent Awakening', 'Foundation Solidification', 'Cultivation Leap', 'Power Surge', 'Realm Breakthrough'
      ],
      'descriptions': [
        'Reach higher cultivation realms through tireless effort',
        'Solidify foundation to prepare for future breakthroughs',
        'Awaken more powerful latent abilities through cultivation',
        'Comprehensively improve strength through systematic cultivation',
        'Break through current realm to advance to higher cultivation levels'
      ],
      'conditions': ['level_reach'],
      'rewards': ['spiritStones', 'experience', 'technique']
    }
  ];

  // Difficulty level configuration
  static const Map<String, Map<String, dynamic>> _difficultyLevels = {
    'easy': {
      'multiplier': 1.0,
      'targetRange': [5, 15],
      'rewardMultiplier': 1.0,
      'prefix': 'Beginner',
    },
    'medium': {
      'multiplier': 1.5,
      'targetRange': [15, 30],
      'rewardMultiplier': 1.5,
      'prefix': 'Intermediate',
    },
    'hard': {
      'multiplier': 2.0,
      'targetRange': [30, 50],
      'rewardMultiplier': 2.0,
      'prefix': 'Advanced',
    },
    'expert': {
      'multiplier': 3.0,
      'targetRange': [50, 100],
      'rewardMultiplier': 3.0,
      'prefix': 'Expert',
    }
  };

  /// Generate personalized task
  static Task generatePersonalizedTask(Player player) {
    // Select appropriate difficulty based on player level
    final difficulty = _selectDifficulty(player.level);
    final difficultyConfig = _difficultyLevels[difficulty]!;

    // Select task type based on player preference
    final category = _selectTaskCategory(player);
    final template = _taskTemplates.firstWhere(
      (t) => t['category'] == category,
      orElse: () => _taskTemplates[_random.nextInt(_taskTemplates.length)],
    );

    // Generate task content
    final taskId = 'ai_generated_${DateTime.now().millisecondsSinceEpoch}';
    final name = _generateTaskName(template, difficultyConfig);
    final description = _generateTaskDescription(template, player);
    final conditions = _generateTaskConditions(template, difficultyConfig, player);
    final rewards = _generateTaskRewards(template, difficultyConfig, player);

    return Task(
      id: taskId,
      name: name,
      description: description,
      type: TaskType.daily, // AI-generated tasks default to daily tasks
      priority: _random.nextInt(10) + 1,
      conditions: conditions,
      rewards: rewards,
      timeLimit: _generateTimeLimit(difficulty),
      repeatable: _random.nextBool(),
    );
  }

  /// Generate task batch
  static List<Task> generateTaskBatch(Player player, int count) {
    final tasks = <Task>[];
    for (int i = 0; i < count; i++) {
      tasks.add(generatePersonalizedTask(player));
    }
    return tasks;
  }

  /// Select difficulty based on player level
  static String _selectDifficulty(int playerLevel) {
    if (playerLevel <= 2) return 'easy';
    if (playerLevel <= 5) return 'medium';
    if (playerLevel <= 10) return 'hard';
    return 'expert';
  }

  /// Select task category based on player behavior
  static String _selectTaskCategory(Player player) {
    // Simplified preference analysis, can be based on player history
    final categories = ['cultivation', 'battle', 'exploration', 'growth'];

    // Select based on player level tendency
    if (player.level < 3) {
      return 'cultivation'; // Low level prefers cultivation
    } else if (player.level < 8) {
      return _random.nextBool() ? 'battle' : 'exploration'; // Mid level prefers battle and exploration
    } else {
      return categories[_random.nextInt(categories.length)]; // High level random
    }
  }

  /// Generate task name
  static String _generateTaskName(Map<String, dynamic> template, Map<String, dynamic> difficultyConfig) {
    final names = template['names'] as List<String>;
    final baseName = names[_random.nextInt(names.length)];
    final prefix = difficultyConfig['prefix'] as String;

    // Randomly decide whether to add prefix
    if (_random.nextDouble() < 0.7) {
      return '$prefix $baseName';
    }
    return baseName;
  }

  /// Generate task description
  static String _generateTaskDescription(Map<String, dynamic> template, Player player) {
    final descriptions = template['descriptions'] as List<String>;
    final baseDescription = descriptions[_random.nextInt(descriptions.length)];

    // Personalize description based on player realm
    final realmName = _getRealmName(player.level);
    final personalizedElements = [
      'As a $realmName cultivator, ',
      'At the $realmName stage, ',
      'With your current $realmName cultivation, ',
    ];

    if (_random.nextDouble() < 0.6) {
      final prefix = personalizedElements[_random.nextInt(personalizedElements.length)];
      return '$prefix$baseDescription.';
    }

    return '$baseDescription.';
  }

  /// Generate task conditions
  static List<TaskCondition> _generateTaskConditions(
    Map<String, dynamic> template,
    Map<String, dynamic> difficultyConfig,
    Player player
  ) {
    final conditionTypes = template['conditions'] as List<String>;
    final targetRange = difficultyConfig['targetRange'] as List<int>;
    final conditions = <TaskCondition>[];

    for (final conditionType in conditionTypes) {
      final baseTarget = targetRange[0] + _random.nextInt(targetRange[1] - targetRange[0]);
      final adjustedTarget = _adjustTargetForPlayer(baseTarget, conditionType, player);

      conditions.add(TaskCondition(
        type: conditionType,
        targetValue: adjustedTarget,
      ));
    }

    return conditions;
  }

  /// Generate task rewards
  static List<TaskReward> _generateTaskRewards(
    Map<String, dynamic> template,
    Map<String, dynamic> difficultyConfig,
    Player player
  ) {
    final rewardTypes = template['rewards'] as List<String>;
    final rewardMultiplier = difficultyConfig['rewardMultiplier'] as double;
    final rewards = <TaskReward>[];

    for (final rewardType in rewardTypes) {
      final baseAmount = _getBaseRewardAmount(rewardType, player.level);
      final finalAmount = (baseAmount * rewardMultiplier).round();

      switch (rewardType) {
        case 'spiritStones':
          rewards.add(TaskReward(type: RewardType.spiritStones, amount: finalAmount));
          break;
        case 'experience':
          rewards.add(TaskReward(type: RewardType.experience, amount: finalAmount));
          break;
        case 'equipment':
          if (_random.nextDouble() < 0.3) { // 30% chance for equipment
            rewards.add(TaskReward(type: RewardType.equipment, amount: 1, itemId: 'random_equipment'));
          }
          break;
        case 'technique':
          if (_random.nextDouble() < 0.2) { // 20% chance for technique
            rewards.add(TaskReward(type: RewardType.technique, amount: 1, itemId: 'random_technique'));
          }
          break;
      }
    }

    return rewards;
  }

  /// Adjust target value for player
  static int _adjustTargetForPlayer(int baseTarget, String conditionType, Player player) {
    switch (conditionType) {
      case 'level_reach':
        return (player.level + 1 + _random.nextInt(3)).clamp(1, 23);
      case 'cultivation_count':
      case 'battle_count':
      case 'exploration_count':
        // Adjust based on player level
        final levelMultiplier = 1.0 + (player.level * 0.1);
        return (baseTarget * levelMultiplier).round();
      default:
        return baseTarget;
    }
  }

  /// Get base reward amount
  static int _getBaseRewardAmount(String rewardType, int playerLevel) {
    final levelMultiplier = 1.0 + (playerLevel * 0.2);

    switch (rewardType) {
      case 'spiritStones':
        return (100 * levelMultiplier).round();
      case 'experience':
        return (50 * levelMultiplier).round();
      default:
        return 1;
    }
  }

  /// Generate time limit
  static int _generateTimeLimit(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 86400; // 24 hours
      case 'medium':
        return 172800; // 48 hours
      case 'hard':
        return 259200; // 72 hours
      case 'expert':
        return 604800; // 7 days
      default:
        return 86400;
    }
  }

  /// Get realm name
  static String _getRealmName(int level) {
    const realmNames = [
      'Mortal', 'Qi Refining', 'Foundation Establishment', 'Golden Core', 'Nascent Soul', 'Soul Formation',
      'Void Refinement', 'Body Integration', 'Mahayana', 'Tribulation Transcendence', 'Ascension', 'True Immortal',
      'Mystic Immortal', 'Golden Immortal', 'Taiyi True Immortal', 'Daluo Golden Immortal', 'Divine Lord', 'True God',
      'Main God', 'Supreme God', 'Primordial Dao Ancestor', 'Primordial Saint', 'Supreme Celestial', 'Eternal Sovereign'
    ];

    if (level < realmNames.length) {
      return realmNames[level];
    }
    return 'Unknown Realm';
  }

  /// Generate special event task
  static Task generateEventTask(String eventType, Player player) {
    switch (eventType) {
      case 'festival':
        return _generateFestivalTask(player);
      case 'emergency':
        return _generateEmergencyTask(player);
      case 'opportunity':
        return _generateOpportunityTask(player);
      default:
        return generatePersonalizedTask(player);
    }
  }

  /// Generate festival task
  static Task _generateFestivalTask(Player player) {
    final festivalNames = ['Immortal Celebration', 'Cultivation Convention', 'Heavenly Dao Feast', 'Spirit Qi Festival', 'Cultivation Festival'];
    final festivalName = festivalNames[_random.nextInt(festivalNames.length)];

    return Task(
      id: 'festival_${DateTime.now().millisecondsSinceEpoch}',
      name: '$festivalName Special Task',
      description: 'Participate in $festivalName to receive generous festival rewards!',
      type: TaskType.daily,
      priority: 10,
      conditions: [
        TaskCondition(type: 'cultivation_count', targetValue: 20),
      ],
      rewards: [
        TaskReward(type: RewardType.spiritStones, amount: 500),
        TaskReward(type: RewardType.experience, amount: 300),
      ],
      timeLimit: 86400,
      repeatable: false,
    );
  }

  /// Generate emergency task
  static Task _generateEmergencyTask(Player player) {
    final emergencyEvents = ['Demon Invasion', 'Heavenly Tribulation', 'Secret Realm Opening', 'Anomaly Appearance'];
    final eventName = emergencyEvents[_random.nextInt(emergencyEvents.length)];

    return Task(
      id: 'emergency_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Emergency: $eventName',
      description: '$eventName! Immediate action required to handle this emergency situation.',
      type: TaskType.daily,
      priority: 15,
      conditions: [
        TaskCondition(type: 'battle_count', targetValue: 10),
      ],
      rewards: [
        TaskReward(type: RewardType.spiritStones, amount: 800),
        TaskReward(type: RewardType.experience, amount: 400),
      ],
      timeLimit: 43200, // 12 hours
      repeatable: false,
    );
  }

  /// Generate opportunity task
  static Task _generateOpportunityTask(Player player) {
    final opportunities = ['Immortal Encounter', 'Treasure Discovery', 'Master\'s Guidance', 'Heavenly Treasure'];
    final opportunityName = opportunities[_random.nextInt(opportunities.length)];

    return Task(
      id: 'opportunity_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Opportunity: $opportunityName',
      description: 'A rare cultivation opportunity has appeared, seize this once-in-a-lifetime chance!',
      type: TaskType.daily,
      priority: 12,
      conditions: [
        TaskCondition(type: 'exploration_count', targetValue: 5),
      ],
      rewards: [
        TaskReward(type: RewardType.spiritStones, amount: 1000),
        TaskReward(type: RewardType.technique, amount: 1, itemId: 'rare_technique'),
      ],
      timeLimit: 172800, // 48 hours
      repeatable: false,
    );
  }
}
