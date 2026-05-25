import 'package:json_annotation/json_annotation.dart';

part 'task.g.dart';

// Task type enum
enum TaskType {
  daily,    // Daily task
  main,     // Main quest
  weekly,   // Weekly task
  achievement, // Achievement task
}

// Task status enum
enum TaskStatus {
  active,     // Active
  completed,  // Completed
  claimed,    // Reward claimed
  locked,     // Locked
}

// Task reward type
enum RewardType {
  spiritStones, // Spirit stones
  experience,   // Experience
  equipment,    // Equipment
  technique,    // Technique
}

// Task reward
@JsonSerializable()
class TaskReward {
  final RewardType type;
  final int amount;
  final String? itemId; // For equipment or technique ID

  TaskReward({
    required this.type,
    required this.amount,
    this.itemId,
  });

  factory TaskReward.fromJson(Map<String, dynamic> json) => _$TaskRewardFromJson(json);
  Map<String, dynamic> toJson() => _$TaskRewardToJson(this);

  String get displayText {
    switch (type) {
      case RewardType.spiritStones:
        return '$amount Spirit Stones';
      case RewardType.experience:
        return '$amount Experience';
      case RewardType.equipment:
        return 'Equipment: ${itemId ?? "Unknown"}';
      case RewardType.technique:
        return 'Technique: ${itemId ?? "Unknown"}';
    }
  }
}

// Task condition
@JsonSerializable()
class TaskCondition {
  final String type; // Condition type: cultivation_count, battle_count, level_reach, etc.
  final int targetValue; // Target value
  final String? parameter; // Additional parameter

  TaskCondition({
    required this.type,
    required this.targetValue,
    this.parameter,
  });

  factory TaskCondition.fromJson(Map<String, dynamic> json) => _$TaskConditionFromJson(json);
  Map<String, dynamic> toJson() => _$TaskConditionToJson(this);
}

// Task template
@JsonSerializable()
class Task {
  final String id;
  final String name;
  final String description;
  final TaskType type;
  final int priority; // Priority for sorting
  final List<TaskCondition> conditions;
  final List<TaskReward> rewards;
  final List<String> prerequisites; // Prerequisite task IDs
  final int? timeLimit; // Time limit in seconds, null means unlimited
  final bool repeatable; // Whether repeatable
  final int playerLevelRequired; // Required player level

  Task({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.priority,
    required this.conditions,
    required this.rewards,
    this.prerequisites = const [],
    this.timeLimit,
    this.repeatable = false,
    this.playerLevelRequired = 0,
  });

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
  Map<String, dynamic> toJson() => _$TaskToJson(this);
}

// Player task progress
@JsonSerializable()
class PlayerTask {
  final String taskId;
  TaskStatus status;
  Map<String, int> progress; // Condition ID -> current progress
  DateTime? startTime;
  DateTime? completedTime;
  DateTime? claimedTime;

  PlayerTask({
    required this.taskId,
    this.status = TaskStatus.active,
    this.progress = const {},
    this.startTime,
    this.completedTime,
    this.claimedTime,
  });

  factory PlayerTask.fromJson(Map<String, dynamic> json) => _$PlayerTaskFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerTaskToJson(this);

  // Check if task is completed
  bool isCompleted(Task task) {
    for (int i = 0; i < task.conditions.length; i++) {
      final condition = task.conditions[i];
      final currentProgress = progress[condition.type] ?? 0;
      if (currentProgress < condition.targetValue) {
        return false;
      }
    }
    return true;
  }

  // Update progress
  bool updateProgress(String conditionType, int value, Task task) {
    progress = Map.from(progress);
    progress[conditionType] = value;

    // Check if just completed
    if (status == TaskStatus.active && isCompleted(task)) {
      status = TaskStatus.completed;
      completedTime = DateTime.now();
      return true; // Return true if task just completed
    }

    return false;
  }

  // Add progress
  bool addProgress(String conditionType, int amount, Task task) {
    final currentProgress = progress[conditionType] ?? 0;
    return updateProgress(conditionType, currentProgress + amount, task);
  }

  // Get progress percentage
  double getProgressPercentage(Task task) {
    if (task.conditions.isEmpty) return 1.0;

    double totalProgress = 0.0;
    for (final condition in task.conditions) {
      final currentProgress = progress[condition.type] ?? 0;
      final conditionProgress = (currentProgress / condition.targetValue).clamp(0.0, 1.0);
      totalProgress += conditionProgress;
    }

    return totalProgress / task.conditions.length;
  }

  // Get progress text
  String getProgressText(Task task) {
    if (task.conditions.length == 1) {
      final condition = task.conditions.first;
      final currentProgress = progress[condition.type] ?? 0;
      return '$currentProgress/${condition.targetValue}';
    } else {
      final percentage = (getProgressPercentage(task) * 100).round();
      return '$percentage%';
    }
  }

  // Check if expired
  bool isExpired(Task task) {
    if (task.timeLimit == null || startTime == null) return false;
    final now = DateTime.now();
    final deadline = startTime!.add(Duration(seconds: task.timeLimit!));
    return now.isAfter(deadline);
  }

  // Get remaining time
  Duration? getRemainingTime(Task task) {
    if (task.timeLimit == null || startTime == null) return null;
    final now = DateTime.now();
    final deadline = startTime!.add(Duration(seconds: task.timeLimit!));
    if (now.isAfter(deadline)) return Duration.zero;
    return deadline.difference(now);
  }
}
