import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/guild.dart';
import '../services/api_service.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import 'guild_chat_screen.dart';

/// 工会详情界面（包含管理功能）
class GuildDetailScreen extends StatefulWidget {
  final Guild guild;

  const GuildDetailScreen({super.key, required this.guild});

  @override
  State<GuildDetailScreen> createState() => _GuildDetailScreenState();
}

class _GuildDetailScreenState extends State<GuildDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();

  Guild? _guild;
  List<Map<String, dynamic>> _contributionRanking = [];
  Map<String, dynamic>? _treasury;
  String? _myPlayerId;

  @override
  void initState() {
    super.initState();
    _guild = widget.guild;
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _myPlayerId = await _apiService.getCloudPlayerId();

    // 先同步玩家数据到云端，确保战力是最新的
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    await gameProvider.syncPlayerDataToCloud();

    await Future.wait([
      _refreshGuildInfo(),
      _loadContributionRanking(),
      _loadTreasury(),
    ]);
  }

  Future<void> _refreshGuildInfo() async {
    final guild = await _apiService.getGuildInfo(_guild!.guildId);
    if (guild != null && mounted) {
      setState(() => _guild = guild);
    }
  }

  Future<void> _loadContributionRanking() async {
    final ranking = await _apiService.getContributionRanking(_guild!.guildId);
    if (mounted) {
      setState(() => _contributionRanking = ranking);
    }
  }

  Future<void> _loadTreasury() async {
    final treasury = await _apiService.getGuildTreasury(_guild!.guildId);
    if (mounted) {
      setState(() => _treasury = treasury);
    }
  }

  bool get _isLeader => _myPlayerId != null && _guild!.isLeader(_myPlayerId!);
  bool get _isElder => _myPlayerId != null && _guild!.isElder(_myPlayerId!);
  bool get _hasAdminPermission => _isLeader || _isElder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_guild == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_guild!.name, style: AppTextStyles.h2),
        backgroundColor: AppColors.primaryMid,
        actions: [
          IconButton(
            icon: Icon(Icons.chat_bubble_outline, color: AppColors.goldPrimary),
            tooltip: l10n.guild_detail_chat_tooltip,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GuildChatScreen(guild: _guild!),
                ),
              );
            },
          ),
          if (_hasAdminPermission)
            IconButton(
              icon: Icon(Icons.settings, color: AppColors.goldPrimary),
              onPressed: _showManagementMenu,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.goldPrimary,
          labelStyle: AppTextStyles.body,
          tabs: [
            Tab(text: l10n.guild_detail_tab_members),
            Tab(text: l10n.guild_detail_tab_treasury),
            Tab(text: l10n.guild_detail_tab_ranking),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildMembersTab(), _buildTreasuryTab(), _buildRankingTab()],
      ),
    );
  }

  /// 成员列表标签页
  Widget _buildMembersTab() {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: _refreshGuildInfo,
      child: ListView(
        padding: EdgeInsets.all(AppSpacing.md),
        children: [
          // 工会信息卡片
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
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
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield, size: 48, color: AppColors.goldPrimary),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _guild!.name,
                            style: AppTextStyles.h2.copyWith(
                              color: AppColors.goldPrimary,
                            ),
                          ),
                          Text(
                            l10n.guild_detail_info_level(_guild!.level),
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(height: AppSpacing.lg * 1.5, color: AppColors.border),
                _buildInfoRow(
                  l10n.guild_detail_info_leader,
                  _guild!.leader?.name ?? l10n.guild_detail_unknown,
                ),
                _buildInfoRow(
                  l10n.guild_detail_info_members,
                  '${_guild!.memberCount}/${_guild!.maxMembers}',
                ),
                _buildInfoRow(
                  l10n.guild_detail_info_total_power,
                  _guild!.stats.totalPower.toString(),
                ),
                SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(
                      l10n.guild_detail_info_announcement,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        _guild!.announcement,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    if (_hasAdminPermission)
                      IconButton(
                        icon: Icon(
                          Icons.edit,
                          size: 20,
                          color: AppColors.goldPrimary,
                        ),
                        onPressed: _editAnnouncement,
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),

          // 成员列表
          Text(l10n.guild_detail_members_list, style: AppTextStyles.h3),
          SizedBox(height: AppSpacing.xs),
          ..._guild!.members.map(
            (member) => Container(
              margin: EdgeInsets.only(bottom: AppSpacing.xs),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryMid.withValues(alpha: 0.4),
                    AppColors.primaryDark.withValues(alpha: 0.6),
                  ],
                ),
                borderRadius: AppRadius.card,
                border: Border.all(color: AppColors.border),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: member.role == 'leader'
                      ? AppColors.goldPrimary
                      : member.role == 'elder'
                      ? AppColors.realmNascent
                      : AppColors.spiritBlue,
                  child: Text(
                    member.name[0],
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(member.name, style: AppTextStyles.body),
                subtitle: Text(
                  l10n.guild_detail_contribution(member.contribution),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (member.role == 'leader'
                                    ? AppColors.goldPrimary
                                    : member.role == 'elder'
                                    ? AppColors.realmNascent
                                    : AppColors.spiritBlue)
                                .withValues(alpha: 0.3),
                        borderRadius: AppRadius.label,
                      ),
                      child: Text(
                        member.roleDisplay,
                        style: AppTextStyles.caption,
                      ),
                    ),
                    if (_hasAdminPermission && member.playerId != _myPlayerId)
                      PopupMenuButton<String>(
                        onSelected: (value) =>
                            _handleMemberAction(value, member),
                        itemBuilder: (context) => [
                          if (_isLeader)
                            PopupMenuItem(
                              value: 'transfer_leader',
                              child: Text(
                                l10n.guild_detail_action_transfer_leader,
                                style: TextStyle(color: AppColors.goldPrimary),
                              ),
                            ),
                          if (_isLeader && member.role == 'member')
                            PopupMenuItem(
                              value: 'promote',
                              child: Text(l10n.guild_detail_action_promote),
                            ),
                          if (_isLeader && member.role == 'elder')
                            PopupMenuItem(
                              value: 'demote',
                              child: Text(l10n.guild_detail_action_demote),
                            ),
                          if (member.role != 'leader')
                            PopupMenuItem(
                              value: 'kick',
                              child: Text(
                                l10n.guild_detail_action_kick,
                                style: TextStyle(color: AppColors.flameRed),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 仓库标签页
  Widget _buildTreasuryTab() {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: _loadTreasury,
      child: ListView(
        padding: EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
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
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.guild_detail_treasury_title, style: AppTextStyles.h3),
                Divider(color: AppColors.border),
                _buildInfoRow(
                  l10n.guild_detail_treasury_spirit_stones,
                  _treasury != null
                      ? _treasury!['spiritStones'].toString()
                      : l10n.guild_detail_treasury_loading,
                ),
                SizedBox(height: AppSpacing.md),
                AppButton(
                  onPressed: _showDonateDialog,
                  type: AppButtonType.primary,
                  text: l10n.guild_detail_donate_button,
                  icon: Icons.volunteer_activism,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 排行榜标签页
  Widget _buildRankingTab() {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: _loadContributionRanking,
      child: _contributionRanking.isEmpty
          ? Center(
              child: Text(
                l10n.guild_detail_ranking_empty,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(AppSpacing.md),
              itemCount: _contributionRanking.length,
              itemBuilder: (context, index) {
                final member = _contributionRanking[index];
                final rank = member['rank'];

                Color rankColor = AppColors.textSecondary;
                if (rank == 1) {
                  rankColor = AppColors.goldPrimary;
                } else if (rank == 2) {
                  rankColor = AppColors.textSecondary;
                } else if (rank == 3) {
                  rankColor = AppColors.rarityUncommon;
                }

                return Container(
                  margin: EdgeInsets.only(bottom: AppSpacing.xs),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryMid.withValues(alpha: 0.4),
                        AppColors.primaryDark.withValues(alpha: 0.6),
                      ],
                    ),
                    borderRadius: AppRadius.card,
                    border: Border.all(color: AppColors.border),
                    boxShadow: rank <= 3
                        ? [
                            BoxShadow(
                              color: rankColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rankColor,
                      child: Text(
                        rank.toString(),
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(member['name'], style: AppTextStyles.body),
                    subtitle: Text(
                      member['role'] == 'leader'
                          ? l10n.guild_detail_role_leader
                          : member['role'] == 'elder'
                          ? l10n.guild_detail_role_elder
                          : l10n.guild_detail_role_member,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: Text(
                      l10n.guild_detail_contribution_amount(
                        member['contribution'],
                      ),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// 管理菜单
  void _showManagementMenu() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasAdminPermission)
              ListTile(
                leading: const Icon(Icons.edit),
                title: Text(l10n.guild_detail_menu_edit_announcement),
                onTap: () {
                  Navigator.pop(context);
                  _editAnnouncement();
                },
              ),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: Text(
                l10n.guild_detail_menu_leave_guild,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                _leaveGuild();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 修改公告
  Future<void> _editAnnouncement() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _guild!.announcement);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryDark,
        title: Text(
          l10n.guild_detail_dialog_edit_announcement,
          style: AppTextStyles.h3,
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: l10n.guild_detail_dialog_edit_announcement,
            hintStyle: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadius.input,
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.input,
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.input,
              borderSide: BorderSide(color: AppColors.goldPrimary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              l10n.common_cancel,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.primary,
            text: l10n.common_confirm,
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await _apiService.updateAnnouncement(
        _guild!.guildId,
        controller.text.trim(),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_announcement_updated,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.primaryMid,
          ),
        );
        await _refreshGuildInfo();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_update_failed,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.flameRed,
          ),
        );
      }
    }
  }

  /// 处理成员操作
  Future<void> _handleMemberAction(String action, GuildMember member) async {
    final l10n = AppLocalizations.of(context)!;
    bool confirmed = false;
    String actionText = '';

    switch (action) {
      case 'kick':
        actionText = l10n.guild_detail_action_kick;
        break;
      case 'promote':
        actionText = l10n.guild_detail_action_promote;
        break;
      case 'demote':
        actionText = l10n.guild_detail_action_demote;
        break;
      case 'transfer_leader':
        actionText = l10n.guild_detail_action_transfer_leader;
        break;
    }

    confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.primaryDark,
            title: Text(
              l10n.guild_detail_confirm_action(actionText),
              style: AppTextStyles.h3,
            ),
            content: Text(
              '${l10n.common_confirm} $actionText ${member.name}?',
              style: AppTextStyles.body,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  l10n.common_cancel,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              AppButton(
                onPressed: () => Navigator.pop(context, true),
                type: action == 'kick'
                    ? AppButtonType.danger
                    : AppButtonType.primary,
                text: l10n.common_confirm,
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    bool success = false;
    switch (action) {
      case 'kick':
        success = await _apiService.kickMember(
          _guild!.guildId,
          member.playerId,
        );
        break;
      case 'promote':
        success = await _apiService.promoteMember(
          _guild!.guildId,
          member.playerId,
        );
        break;
      case 'demote':
        success = await _apiService.demoteMember(
          _guild!.guildId,
          member.playerId,
        );
        break;
      case 'transfer_leader':
        success = await _apiService.transferLeader(
          _guild!.guildId,
          member.playerId,
        );
        break;
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.guild_detail_action_success(actionText),
            style: AppTextStyles.body,
          ),
          backgroundColor: AppColors.primaryMid,
        ),
      );
      await _refreshGuildInfo();
      await _loadContributionRanking();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.guild_detail_action_failed(actionText),
            style: AppTextStyles.body,
          ),
          backgroundColor: AppColors.flameRed,
        ),
      );
    }
  }

  /// 捐献对话框
  Future<void> _showDonateDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;

    if (player == null) return;

    int donateAmount = 100;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.primaryDark,
          title: Text(
            l10n.guild_detail_donate_dialog_title,
            style: AppTextStyles.h3,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l10n.guild_detail_treasury_spirit_stones}: ${player.spiritStones}',
                style: AppTextStyles.body,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                '${l10n.guild_detail_donate_button}: $donateAmount',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.goldPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: donateAmount.toDouble(),
                min: 100,
                max: player.spiritStones.toDouble().clamp(100, 10000),
                divisions: ((player.spiritStones / 100).clamp(1, 100)).toInt(),
                label: donateAmount.toString(),
                activeColor: AppColors.goldPrimary,
                inactiveColor: AppColors.goldPrimary.withValues(alpha: 0.3),
                onChanged: (value) {
                  setState(() => donateAmount = value.toInt());
                },
              ),
              Text(
                '${l10n.guild_detail_contribution((donateAmount * 0.1).toInt())}',
                style: AppTextStyles.body.copyWith(color: AppColors.jadeGreen),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                l10n.common_cancel,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            AppButton(
              onPressed: () => Navigator.pop(context, true),
              type: AppButtonType.primary,
              text: l10n.guild_detail_donate_button,
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      if (player.spiritStones < donateAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_insufficient_stones,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.flameRed,
          ),
        );
        return;
      }

      final donateResult = await _apiService.donateToGuild(
        _guild!.guildId,
        donateAmount,
      );

      if (donateResult != null && mounted) {
        // 扣除玩家灵石
        player.spiritStones -= donateAmount;
        await gameProvider.saveGameData();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.guild_detail_action_success(l10n.guild_detail_donate_button)}! ${l10n.guild_detail_contribution(donateResult['contribution'])}',
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.primaryMid,
          ),
        );

        await _loadTreasury();
        await _refreshGuildInfo();
        await _loadContributionRanking();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_donate_failed,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.flameRed,
          ),
        );
      }
    }
  }

  /// 退出工会
  Future<void> _leaveGuild() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isLeader) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.guild_notif_leader_cannot_leave,
            style: AppTextStyles.body,
          ),
          backgroundColor: AppColors.flameRed,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryDark,
        title: Text(
          l10n.guild_detail_leave_dialog_title,
          style: AppTextStyles.h3,
        ),
        content: Text(
          l10n.guild_dialog_leave_confirm(_guild!.name),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              l10n.common_cancel,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.danger,
            text: l10n.guild_button_leave,
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.leaveGuild(_guild!.guildId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_leave_success,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.primaryMid,
          ),
        );
        Navigator.pop(context, true); // 返回并刷新
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.guild_detail_leave_failed,
              style: AppTextStyles.body,
            ),
            backgroundColor: AppColors.flameRed,
          ),
        );
      }
    }
  }
}
