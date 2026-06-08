import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/guild.dart';
import '../services/api_service.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import 'boss_room_screen.dart';
import 'guild_detail_screen.dart';

/// 工会界面
class GuildScreen extends StatefulWidget {
  const GuildScreen({super.key});

  @override
  State<GuildScreen> createState() => _GuildScreenState();
}

class _GuildScreenState extends State<GuildScreen>
    with SingleTickerProviderStateMixin {
  static const int _guildTabCount = 4;

  late TabController _tabController;
  final ApiService _apiService = ApiService();

  Guild? _myGuild;
  List<Guild> _searchResults = [];
  List<Map<String, dynamic>> _guildRanking = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _createTabController();
    _loadMyGuild();
    _loadGuildRanking();
  }

  void _createTabController({int initialIndex = 0}) {
    _tabController = TabController(
      length: _guildTabCount,
      initialIndex: initialIndex.clamp(0, _guildTabCount - 1),
      vsync: this,
    );
  }

  void _ensureTabControllerLength() {
    if (_tabController.length == _guildTabCount) return;

    final previousIndex = _tabController.index.clamp(0, _guildTabCount - 1);
    _tabController.dispose();
    _createTabController(initialIndex: previousIndex);
  }

  @override
  void reassemble() {
    super.reassemble();
    _ensureTabControllerLength();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// 加载我的工会
  Future<void> _loadMyGuild() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final guild = await _apiService.getMyGuild();
      if (mounted) {
        setState(() {
          _myGuild = guild;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              '${AppLocalizations.of(context)!.guild_notif_sync_failed}: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// 加载工会排行榜
  Future<void> _loadGuildRanking() async {
    final ranking = await _apiService.getGuildRanking(type: 'power', limit: 50);
    if (mounted) {
      setState(() => _guildRanking = ranking);
    }
  }

  /// 搜索工会
  Future<void> _searchGuilds() async {
    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    try {
      final results = await _apiService.searchGuilds(
        keyword: _searchController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              '${AppLocalizations.of(context)!.guild_notif_sync_failed}: $e';
          _isSearching = false;
        });
      }
    }
  }

  /// 创建工会对话框
  Future<void> _showCreateGuildDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;

    if (player == null) return;

    const int createCost = 1000;
    if (player.spiritStones < createCost) {
      _showMessage(l10n.guild_notif_insufficient_stones(createCost));
      return;
    }

    final TextEditingController nameController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(l10n.guild_dialog_create_title, style: AppTextStyles.h3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.guild_dialog_create_cost(createCost),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: nameController,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                labelText: l10n.guild_dialog_name_label,
                labelStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: l10n.guild_dialog_name_hint,
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.goldPrimary),
                ),
              ),
              maxLength: 20,
            ),
          ],
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.pop(context, false),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.primary,
            text: l10n.guild_dialog_create_button,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      final l10n = AppLocalizations.of(context)!;
      setState(() => _isLoading = true);

      final syncSuccess = await _apiService.syncPlayerToCloud(
        playerName: player.name,
        level: player.level,
        power:
            (player.actualAttack +
                    player.actualDefense +
                    player.actualMaxHealth / 10)
                .toInt(),
      );

      if (!syncSuccess) {
        setState(() => _isLoading = false);
        _showMessage(l10n.guild_notif_sync_failed);
        return;
      }

      final guild = await _apiService.createGuild(nameController.text.trim());

      setState(() => _isLoading = false);

      if (guild != null) {
        player.spiritStones -= createCost;
        await gameProvider.saveGameData();

        setState(() => _myGuild = guild);
        _showMessage(l10n.guild_notif_create_success);
        _tabController.animateTo(0);
      } else {
        _showMessage(l10n.guild_notif_create_failed);
      }
    }
  }

  /// 加入工会（直接加入）
  Future<void> _joinGuild(Guild guild) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.inkMid,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(
            color: AppColors.goldPrimary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        title: Text(l10n.guild_dialog_join_title, style: AppTextStyles.h3),
        content: Text(
          l10n.guild_dialog_join_confirm(guild.name),
          style: AppTextStyles.body,
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.pop(context, false),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.primary,
            text: l10n.common_confirm,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);

      final success = await _apiService.joinGuild(guild.guildId);

      setState(() => _isLoading = false);

      if (success) {
        _showMessage(l10n.guild_notif_join_success);
        await _loadMyGuild();
        _tabController.animateTo(0);
      } else {
        _showMessage(l10n.guild_notif_join_failed);
      }
    }
  }

  /// 申请加入工会
  Future<void> _applyToGuild(Guild guild) async {
    final l10n = AppLocalizations.of(context)!;
    final TextEditingController messageController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.inkMid,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(
            color: AppColors.goldPrimary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        title: Text(l10n.guild_dialog_apply_title, style: AppTextStyles.h3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.guild_dialog_apply_guild(guild.name),
              style: AppTextStyles.body,
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: messageController,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                labelText: l10n.guild_dialog_apply_message_label,
                labelStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: l10n.guild_dialog_apply_message_hint,
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.button,
                  borderSide: BorderSide(color: AppColors.goldPrimary),
                ),
              ),
              maxLength: 100,
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.pop(context, false),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.primary,
            text: l10n.guild_dialog_apply_button,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // TODO: 这里需要后端支持申请功能
      // 暂时显示提示信息
      _showMessage(l10n.guild_notif_apply_submitted);

      // 暂时使用直接加入的方式
      setState(() => _isLoading = true);
      final success = await _apiService.joinGuild(guild.guildId);
      setState(() => _isLoading = false);

      if (success) {
        await _loadMyGuild();
        _tabController.animateTo(0);
      }
    }

    messageController.dispose();
  }

  /// 退出工会
  Future<void> _leaveGuild() async {
    final l10n = AppLocalizations.of(context)!;
    if (_myGuild == null) return;

    final playerId = await _apiService.getCloudPlayerId();
    if (playerId == null) return;

    // 检查是否是会长
    if (_myGuild!.isLeader(playerId)) {
      _showMessage(l10n.guild_notif_leader_cannot_leave);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.inkMid,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(
            color: AppColors.goldPrimary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        title: Text(l10n.guild_dialog_leave_title, style: AppTextStyles.h3),
        content: Text(
          l10n.guild_dialog_leave_confirm(_myGuild!.name),
          style: AppTextStyles.body,
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.pop(context, false),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () => Navigator.pop(context, true),
            type: AppButtonType.danger,
            text: l10n.guild_button_leave,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);

      final success = await _apiService.leaveGuild(_myGuild!.guildId);

      setState(() => _isLoading = false);

      if (success) {
        setState(() => _myGuild = null);
        _showMessage(l10n.guild_notif_leave_success);
      } else {
        _showMessage(l10n.guild_notif_leave_failed);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    _ensureTabControllerLength();

    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.inkDark,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.guild_title, style: AppTextStyles.h2),
        backgroundColor: AppColors.inkMid,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.goldPrimary,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          tabs: [
            Tab(text: l10n.guild_tab_my_guild),
            Tab(text: l10n.main_menu_world_boss),
            Tab(text: l10n.guild_tab_search),
            Tab(text: l10n.guild_tab_ranking),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildMyGuildTab(),
          const BossRoomScreen(embedded: true),
          _buildSearchTab(),
          _buildRankingTab(),
        ],
      ),
    );
  }

  /// 我的工会标签页
  Widget _buildMyGuildTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              style: AppTextStyles.body.copyWith(color: AppColors.flameRed),
            ),
            SizedBox(height: AppSpacing.md),
            AppButton(
              onPressed: _loadMyGuild,
              type: AppButtonType.primary,
              text: l10n.guild_error_retry,
            ),
          ],
        ),
      );
    }

    if (_myGuild == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.groups_outlined,
              size: 80,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              l10n.guild_empty_not_joined,
              style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
            ),
            SizedBox(height: AppSpacing.xl),
            AppButton(
              onPressed: _showCreateGuildDialog,
              type: AppButtonType.primary,
              text: l10n.guild_button_create,
              icon: Icons.add,
            ),
            SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => _tabController.animateTo(1),
              icon: Icon(Icons.search, color: AppColors.goldPrimary),
              label: Text(
                l10n.guild_button_search,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.goldPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                side: BorderSide(color: AppColors.goldPrimary, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/guild/guild_badge.png', width: 80, height: 80),
          SizedBox(height: AppSpacing.md),
          Text(
            l10n.guild_info_name(_myGuild!.name),
            style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            l10n.guild_info_level_members(
              _myGuild!.level,
              _myGuild!.memberCount,
              _myGuild!.maxMembers,
            ),
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          SizedBox(height: AppSpacing.lg),
          AppButton(
            onPressed: () => _openGuildDetail(_myGuild!),
            type: AppButtonType.primary,
            text: l10n.guild_button_view_details,
            icon: Icons.info,
          ),
          SizedBox(height: AppSpacing.sm),
          AppButton(
            onPressed: _leaveGuild,
            type: AppButtonType.danger,
            text: l10n.guild_button_leave,
            icon: Icons.exit_to_app,
          ),
        ],
      ),
    );
  }

  /// 打开工会详情
  Future<void> _openGuildDetail(Guild guild) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => GuildDetailScreen(guild: guild)),
    );

    if (result == true) {
      await _loadMyGuild();
    }
  }

  /// 搜索工会标签页
  Widget _buildSearchTab() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: AppSpacing.paddingMd,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    labelText: l10n.guild_search_label,
                    labelStyle: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    hintText: l10n.guild_search_hint,
                    hintStyle: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.goldPrimary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.button,
                      borderSide: BorderSide(color: AppColors.goldPrimary),
                    ),
                  ),
                  onSubmitted: (_) => _searchGuilds(),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              AppButton(
                onPressed: _searchGuilds,
                type: AppButtonType.primary,
                text: l10n.guild_search_button,
                size: AppButtonSize.small,
              ),
            ],
          ),
        ),
        Expanded(
          child: _isSearching
              ? const Center(child: CircularProgressIndicator())
              : _searchResults.isEmpty
              ? Center(
                  child: Text(
                    l10n.guild_search_empty,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: AppSpacing.paddingMd,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final guild = _searchResults[index];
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
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppShadows.small,
                      ),
                      child: Padding(
                        padding: AppSpacing.paddingMd,
                        child: Row(
                          children: [
                            Icon(
                              Icons.shield,
                              size: 40,
                              color: AppColors.goldPrimary,
                            ),
                            SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    guild.name,
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.xs),
                                  Text(
                                    l10n.guild_search_level_members(
                                      guild.level,
                                      guild.memberCount,
                                      guild.maxMembers,
                                    ),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    l10n.guild_search_total_power(
                                      guild.stats.totalPower,
                                    ),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.goldPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm),
                            // 如果玩家已经加入工会，显示"已加入"标签
                            _myGuild != null
                                ? Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.jadeGreen.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.full,
                                      ),
                                      border: Border.all(
                                        color: AppColors.jadeGreen,
                                      ),
                                    ),
                                    child: Text(
                                      l10n.guild_search_status_joined,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.jadeGreen,
                                      ),
                                    ),
                                  )
                                // 如果工会已满，显示"已满"标签
                                : guild.isFull
                                ? Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.textSecondary.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.full,
                                      ),
                                      border: Border.all(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    child: Text(
                                      l10n.guild_search_status_full,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  )
                                // 否则显示"加入"和"申请"按钮
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppButton(
                                        onPressed: () => _joinGuild(guild),
                                        type: AppButtonType.primary,
                                        text: l10n.guild_search_button_join,
                                        size: AppButtonSize.small,
                                      ),
                                      SizedBox(height: AppSpacing.xs),
                                      AppButton(
                                        onPressed: () => _applyToGuild(guild),
                                        type: AppButtonType.secondary,
                                        text: l10n.guild_search_button_apply,
                                        size: AppButtonSize.small,
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// 排行榜标签页
  Widget _buildRankingTab() {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: _loadGuildRanking,
      child: _guildRanking.isEmpty
          ? Center(
              child: Text(
                l10n.guild_ranking_empty,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : ListView.builder(
              padding: AppSpacing.paddingMd,
              itemCount: _guildRanking.length,
              itemBuilder: (context, index) {
                final guild = _guildRanking[index];
                final rank = index + 1; // 使用索引+1作为排名

                Color rankColor = AppColors.textSecondary;
                if (rank == 1) {
                  rankColor = AppColors.goldPrimary;
                } else if (rank == 2) {
                  rankColor = AppColors.textSecondary;
                } else if (rank == 3) {
                  rankColor = const Color(0xFFCD7F32);
                }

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
                      color: rank <= 3 ? rankColor : AppColors.border,
                      width: rank <= 3 ? 2 : 1,
                    ),
                    boxShadow: rank <= 3
                        ? [
                            BoxShadow(
                              color: rankColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : AppShadows.small,
                  ),
                  child: Padding(
                    padding: AppSpacing.paddingMd,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                rankColor.withValues(alpha: 0.3),
                                rankColor.withValues(alpha: 0.1),
                              ],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: rankColor, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              rank.toString(),
                              style: AppTextStyles.body.copyWith(
                                color: rankColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guild['name'] ??
                                    l10n.guild_ranking_unknown_guild,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.guild_ranking_leader(
                                  guild['leaderName'] ??
                                      (guild['members'] as List?)
                                          ?.cast<Map<String, dynamic>>()
                                          .firstWhere(
                                            (m) => m['role'] == 'leader',
                                            orElse: () => const {},
                                          )['name'] ??
                                      guild['leaderId'] ??
                                      l10n.guild_ranking_unknown_leader,
                                ),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                l10n.guild_ranking_level_members(
                                  guild['level'] ?? 1,
                                  guild['stats']?['memberCount'] ?? 0,
                                ),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l10n.guild_ranking_total_power,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              (guild['stats']?['totalPower'] ?? 0).toString(),
                              style: AppTextStyles.numberLarge.copyWith(
                                color: AppColors.goldPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
