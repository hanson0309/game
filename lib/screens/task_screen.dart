import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_progress_bar.dart';
import '../l10n/app_localizations.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          l10n.task_center_title,
          style: AppTextStyles.h2,
        ),
        backgroundColor: AppColors.primaryMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => _generateAITasks(context),
            icon: Icon(Icons.auto_awesome, color: AppColors.goldPrimary),
            tooltip: l10n.task_generate_ai_tooltip,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          tabs: [
            Tab(text: l10n.task_type_daily),
            Tab(text: l10n.task_type_main),
            Tab(text: l10n.task_type_weekly),
            Tab(text: l10n.task_type_completed),
          ],
        ),
      ),
      body: Consumer2<TaskService, GameProvider>(
        builder: (context, taskService, gameProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildTaskList(taskService, gameProvider, TaskType.daily),
              _buildTaskList(taskService, gameProvider, TaskType.main),
              _buildTaskList(taskService, gameProvider, TaskType.weekly),
              _buildCompletedTaskList(taskService, gameProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskList(TaskService taskService, GameProvider gameProvider, TaskType type) {
    final tasks = taskService.allTasks.where((task) => task.type == type).toList();
    final availableTasks = tasks.where((task) {
      final playerTask = taskService.getPlayerTask(task.id);
      return playerTask?.status == TaskStatus.active;
    }).toList();

    if (availableTasks.isEmpty) {
      return _buildEmptyState(_getEmptyMessage(type));
    }

    return ListView.builder(
      padding: AppSpacing.paddingMd,
      itemCount: availableTasks.length,
      itemBuilder: (context, index) {
        final task = availableTasks[index];
        final playerTask = taskService.getPlayerTask(task.id);
        return _buildTaskCard(task, playerTask, taskService, gameProvider);
      },
    );
  }

  Widget _buildCompletedTaskList(TaskService taskService, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final completedTasks = taskService.completedTasks;
    final claimedTasks = taskService.allTasks.where((task) {
      final playerTask = taskService.getPlayerTask(task.id);
      return playerTask?.status == TaskStatus.claimed;
    }).toList();

    final allCompletedTasks = [...completedTasks, ...claimedTasks];

    if (allCompletedTasks.isEmpty) {
      return _buildEmptyState(l10n.task_empty_message);
    }

    return ListView.builder(
      padding: AppSpacing.paddingMd,
      itemCount: allCompletedTasks.length,
      itemBuilder: (context, index) {
        final task = allCompletedTasks[index];
        final playerTask = taskService.getPlayerTask(task.id);
        return _buildTaskCard(task, playerTask, taskService, gameProvider);
      },
    );
  }

  Widget _buildTaskCard(Task task, PlayerTask? playerTask, TaskService taskService, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final isCompleted = playerTask?.status == TaskStatus.completed;
    final isClaimed = playerTask?.status == TaskStatus.claimed;
    final isActive = playerTask?.status == TaskStatus.active;
    final canClaim = isCompleted && !isClaimed;

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.6),
            AppColors.primaryDark.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(
          color: canClaim
              ? AppColors.goldPrimary
              : isClaimed
                  ? AppColors.jadeGreen.withValues(alpha: 0.5)
                  : AppColors.border,
          width: canClaim ? 2 : 1,
        ),
        boxShadow: canClaim ? AppShadows.goldGlow : AppShadows.small,
      ),
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // 任务标题和状态
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildTaskTypeIcon(task.type),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _getLocalizedTaskName(task, l10n),
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: isClaimed ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      _getLocalizedTaskDescription(task, l10n),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusIcon(playerTask?.status ?? TaskStatus.locked),
            ],
          ),

          const SizedBox(height: 12),

          // 进度条
          if (playerTask != null && isActive)
            _buildProgressBar(task, playerTask),

          // 时间限制
          if (task.timeLimit != null && playerTask != null && isActive)
            _buildTimeLimit(task, playerTask),

          const SizedBox(height: 12),

          // 奖励展示
          _buildRewards(task.rewards),

          const SizedBox(height: 12),

          // 操作按钮
          if (canClaim)
            _buildClaimButton(task, taskService, gameProvider)
          else if (isClaimed)
            _buildClaimedIndicator()
          else if (isActive && playerTask != null)
            _buildProgressText(task, playerTask),
        ],
      ),
      ),
    );
  }

  Widget _buildTaskTypeIcon(TaskType type) {
    IconData icon;
    Color color;

    switch (type) {
      case TaskType.daily:
        icon = Icons.today;
        color = AppColors.flameRed;
        break;
      case TaskType.main:
        icon = Icons.flag;
        color = AppColors.spiritBlue;
        break;
      case TaskType.weekly:
        icon = Icons.calendar_today;
        color = AppColors.rarityEpic;
        break;
      case TaskType.achievement:
        icon = Icons.emoji_events;
        color = AppColors.goldPrimary;
        break;
    }

    return Icon(icon, color: color, size: 20);
  }

  Widget _buildStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.active:
        return Icon(Icons.play_circle, color: AppColors.spiritBlue, size: 24);
      case TaskStatus.completed:
        return Icon(Icons.check_circle, color: AppColors.goldPrimary, size: 24);
      case TaskStatus.claimed:
        return Icon(Icons.check_circle, color: AppColors.jadeGreen, size: 24);
      case TaskStatus.locked:
        return Icon(Icons.lock, color: AppColors.textSecondary, size: 24);
    }
  }

  Widget _buildProgressBar(Task task, PlayerTask playerTask) {
    final l10n = AppLocalizations.of(context)!;
    final progress = playerTask.getProgressPercentage(task);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.task_progress_label,
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              playerTask.getProgressText(task),
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        AppProgressBar(
          value: progress,
          type: AppProgressBarType.exp,
          height: 6,
        ),
      ],
    );
  }

  Widget _buildTimeLimit(Task task, PlayerTask playerTask) {
    final l10n = AppLocalizations.of(context)!;
    final remainingTime = playerTask.getRemainingTime(task);
    if (remainingTime == null) return const SizedBox.shrink();

    final hours = remainingTime.inHours;
    final minutes = remainingTime.inMinutes % 60;

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.timer, color: AppColors.flameRed, size: 16),
          SizedBox(width: AppSpacing.xs),
          Text(
            l10n.task_time_remaining(hours, minutes),
            style: AppTextStyles.caption.copyWith(color: AppColors.flameRed),
          ),
        ],
      ),
    );
  }

  Widget _buildRewards(List<TaskReward> rewards) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: rewards.map((reward) => _buildRewardChip(reward)).toList(),
    );
  }

  Widget _buildRewardChip(TaskReward reward) {
    IconData icon;
    Color color;

    switch (reward.type) {
      case RewardType.spiritStones:
        icon = Icons.diamond;
        color = AppColors.spiritBlue;
        break;
      case RewardType.experience:
        icon = Icons.star;
        color = AppColors.goldPrimary;
        break;
      case RewardType.equipment:
        icon = Icons.shield;
        color = AppColors.jadeGreen;
        break;
      case RewardType.technique:
        icon = Icons.book;
        color = AppColors.rarityEpic;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          SizedBox(width: AppSpacing.xs),
          Text(
            _getRewardDisplayText(reward),
            style: AppTextStyles.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimButton(Task task, TaskService taskService, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    return AppButton(
      onPressed: () {
        AudioService().playCoinsSound();
        final rewards = taskService.claimTaskReward(task.id, gameProvider.player!);
        if (rewards != null) {
          _showRewardNotification(task, rewards);
        }
      },
      type: AppButtonType.primary,
      text: l10n.task_claim_reward,
      width: double.infinity,
    );
  }

  Widget _buildClaimedIndicator() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.jadeGreen.withValues(alpha: 0.2),
        borderRadius: AppRadius.button,
        border: Border.all(color: AppColors.jadeGreen.withValues(alpha: 0.5)),
      ),
      child: Text(
        l10n.task_status_completed,
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(
          color: AppColors.jadeGreen,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProgressText(Task task, PlayerTask playerTask) {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      l10n.task_progress(playerTask.getProgressText(task)),
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _getEmptyMessage(TaskType type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case TaskType.daily:
        return l10n.task_daily_all_complete;
      case TaskType.main:
        return l10n.task_main_all_complete;
      case TaskType.weekly:
        return l10n.task_weekly_all_complete;
      case TaskType.achievement:
        return l10n.task_achievement_all_complete;
    }
  }

  void _showRewardNotification(Task task, Map<String, dynamic> rewards) {
    final l10n = AppLocalizations.of(context)!;
    final List<String> rewardMessages = [];
    
    rewards.forEach((key, value) {
      String rewardName;
      switch (key) {
        case 'spiritStones':
          rewardName = l10n.task_reward_spirit_stones;
          break;
        case 'experience':
        case 'exp':
          rewardName = l10n.task_reward_experience;
          break;
        case 'cultivationPoints':
          rewardName = l10n.task_reward_cultivation_points;
          break;
        default:
          rewardName = key;
      }
      rewardMessages.add('$rewardName +$value');
    });
    FloatingNotification.showReward(
      context,
      l10n.task_reward_notification(
        _getLocalizedTaskName(task, l10n),
        rewardMessages.join(l10n.task_reward_separator),
      ),
    );
  }

  void _generateAITasks(BuildContext context) {
    final taskService = Provider.of<TaskService>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    final l10n = AppLocalizations.of(context)!;

    if (player == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.goldPrimary),
            SizedBox(width: AppSpacing.sm),
            Text(
              l10n.task_ai_generator_title,
              style: AppTextStyles.h3,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.task_ai_generator_description,
              style: AppTextStyles.body,
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              l10n.task_ai_generator_bullet_difficulty,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              l10n.task_ai_generator_bullet_type,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              l10n.task_ai_generator_bullet_rewards,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.common_cancel,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
          ),
          AppButton(
            onPressed: () {
              Navigator.of(context).pop();
              taskService.generateAITasks(player, count: 3);
              _showAITasksGeneratedDialog(context);
            },
            type: AppButtonType.primary,
            text: l10n.task_generate_ai_button,
          ),
        ],
      ),
    );
  }

  String _getRewardDisplayText(TaskReward reward) {
    final l10n = AppLocalizations.of(context)!;
    switch (reward.type) {
      case RewardType.spiritStones:
        return l10n.task_reward_amount(reward.amount, l10n.task_reward_spirit_stones);
      case RewardType.experience:
        return l10n.task_reward_amount(reward.amount, l10n.task_reward_experience);
      case RewardType.equipment:
        return l10n.task_reward_item(l10n.task_reward_equipment, reward.itemId ?? l10n.common_unknown);
      case RewardType.technique:
        return l10n.task_reward_item(l10n.task_reward_technique, reward.itemId ?? l10n.common_unknown);
    }
  }

  String _getLocalizedTaskName(Task task, AppLocalizations l10n) {
    switch (task.id) {
      case 'daily_cultivation_10':
        return l10n.task_name_daily_cultivation_10;
      case 'daily_cultivation_30':
        return l10n.task_name_daily_cultivation_30;
      case 'daily_cultivation_50':
        return l10n.task_name_daily_cultivation_50;
      case 'daily_shop_1':
        return l10n.task_name_daily_shop_1;
      default:
        return task.name;
    }
  }

  String _getLocalizedTaskDescription(Task task, AppLocalizations l10n) {
    switch (task.id) {
      case 'daily_cultivation_10':
        return l10n.task_desc_daily_cultivation_10;
      case 'daily_cultivation_30':
        return l10n.task_desc_daily_cultivation_30;
      case 'daily_cultivation_50':
        return l10n.task_desc_daily_cultivation_50;
      case 'daily_shop_1':
        return l10n.task_desc_daily_shop_1;
      default:
        return task.description;
    }
  }

  void _showAITasksGeneratedDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.jadeGreen),
            SizedBox(width: AppSpacing.sm),
            Text(
              l10n.task_ai_generated_title,
              style: AppTextStyles.h3,
            ),
          ],
        ),
        content: Text(
          l10n.task_ai_generated_message,
          style: AppTextStyles.body,
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.primary,
            text: l10n.button_confirm,
          ),
        ],
      ),
    );
  }
}
