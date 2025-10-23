import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/guild.dart';
import '../services/api_service.dart';
import '../providers/game_provider.dart';
import 'guild_chat_screen.dart';

/// 工会详情界面（包含管理功能）
class GuildDetailScreen extends StatefulWidget {
  final Guild guild;

  const GuildDetailScreen({super.key, required this.guild});

  @override
  State<GuildDetailScreen> createState() => _GuildDetailScreenState();
}

class _GuildDetailScreenState extends State<GuildDetailScreen> with SingleTickerProviderStateMixin {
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
    if (_guild == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_guild!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: '工会聊天',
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
              icon: const Icon(Icons.settings),
              onPressed: _showManagementMenu,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '成员'),
            Tab(text: '仓库'),
            Tab(text: '排行'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMembersTab(),
          _buildTreasuryTab(),
          _buildRankingTab(),
        ],
      ),
    );
  }

  /// 成员列表标签页
  Widget _buildMembersTab() {
    return RefreshIndicator(
      onRefresh: _refreshGuildInfo,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 工会信息卡片
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shield, size: 48, color: Colors.amber),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _guild!.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('等级 ${_guild!.level}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildInfoRow('会长', _guild!.leader?.name ?? '未知'),
                  _buildInfoRow('成员', '${_guild!.memberCount}/${_guild!.maxMembers}'),
                  _buildInfoRow('总战力', _guild!.stats.totalPower.toString()),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('公告：', style: TextStyle(color: Colors.grey)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _guild!.announcement,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      if (_hasAdminPermission)
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: _editAnnouncement,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 成员列表
          const Text(
            '成员列表',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._guild!.members.map((member) => Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: member.role == 'leader' 
                    ? Colors.amber 
                    : member.role == 'elder'
                        ? Colors.purple
                        : Colors.blue,
                child: Text(member.name[0]),
              ),
              title: Text(member.name),
              subtitle: Text('贡献度: ${member.contribution}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text(member.roleDisplay),
                    backgroundColor: member.role == 'leader'
                        ? Colors.amber.withOpacity(0.3)
                        : member.role == 'elder'
                            ? Colors.purple.withOpacity(0.3)
                            : Colors.blue.withOpacity(0.3),
                  ),
                  if (_hasAdminPermission && member.playerId != _myPlayerId)
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleMemberAction(value, member),
                      itemBuilder: (context) => [
                        if (_isLeader && member.role == 'member')
                          const PopupMenuItem(
                            value: 'promote',
                            child: Text('任命为长老'),
                          ),
                        if (_isLeader && member.role == 'elder')
                          const PopupMenuItem(
                            value: 'demote',
                            child: Text('撤销长老'),
                          ),
                        if (member.role != 'leader')
                          const PopupMenuItem(
                            value: 'kick',
                            child: Text('踢出工会', style: TextStyle(color: Colors.red)),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  /// 仓库标签页
  Widget _buildTreasuryTab() {
    return RefreshIndicator(
      onRefresh: _loadTreasury,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '工会仓库',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  _buildInfoRow(
                    '灵石',
                    _treasury != null 
                        ? _treasury!['spiritStones'].toString()
                        : '加载中...',
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _showDonateDialog,
                    icon: const Icon(Icons.volunteer_activism),
                    label: const Text('捐献灵石'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 排行榜标签页
  Widget _buildRankingTab() {
    return RefreshIndicator(
      onRefresh: _loadContributionRanking,
      child: _contributionRanking.isEmpty
          ? const Center(child: Text('暂无数据'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _contributionRanking.length,
              itemBuilder: (context, index) {
                final member = _contributionRanking[index];
                final rank = member['rank'];
                
                Color rankColor = Colors.grey;
                if (rank == 1) rankColor = Colors.amber;
                else if (rank == 2) rankColor = Colors.grey[400]!;
                else if (rank == 3) rankColor = Colors.brown[300]!;
                
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rankColor,
                      child: Text(
                        rank.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(member['name']),
                    subtitle: Text(member['role'] == 'leader' 
                        ? '会长' 
                        : member['role'] == 'elder'
                            ? '长老'
                            : '成员'),
                    trailing: Text(
                      '${member['contribution']} 贡献',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// 管理菜单
  void _showManagementMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasAdminPermission)
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('修改公告'),
                onTap: () {
                  Navigator.pop(context);
                  _editAnnouncement();
                },
              ),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text('退出工会', style: TextStyle(color: Colors.red)),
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
    final controller = TextEditingController(text: _guild!.announcement);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('修改公告'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: '输入新公告',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定'),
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
          const SnackBar(content: Text('公告已更新')),
        );
        await _refreshGuildInfo();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('更新失败')),
        );
      }
    }
  }

  /// 处理成员操作
  Future<void> _handleMemberAction(String action, GuildMember member) async {
    bool confirmed = false;
    String actionText = '';
    
    switch (action) {
      case 'kick':
        actionText = '踢出';
        break;
      case 'promote':
        actionText = '任命为长老';
        break;
      case 'demote':
        actionText = '撤销长老职位';
        break;
    }
    
    confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认$actionText'),
        content: Text('确定要$actionText ${member.name} 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: action == 'kick' ? Colors.red : null,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) return;

    bool success = false;
    switch (action) {
      case 'kick':
        success = await _apiService.kickMember(_guild!.guildId, member.playerId);
        break;
      case 'promote':
        success = await _apiService.promoteMember(_guild!.guildId, member.playerId);
        break;
      case 'demote':
        success = await _apiService.demoteMember(_guild!.guildId, member.playerId);
        break;
    }
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$actionText成功')),
      );
      await _refreshGuildInfo();
      await _loadContributionRanking();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$actionText失败')),
      );
    }
  }

  /// 捐献对话框
  Future<void> _showDonateDialog() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    
    if (player == null) return;

    int donateAmount = 100;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('捐献灵石'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('当前灵石: ${player.spiritStones}'),
              const SizedBox(height: 16),
              Text('捐献数量: $donateAmount'),
              Slider(
                value: donateAmount.toDouble(),
                min: 100,
                max: player.spiritStones.toDouble().clamp(100, 10000),
                divisions: ((player.spiritStones / 100).clamp(1, 100)).toInt(),
                label: donateAmount.toString(),
                onChanged: (value) {
                  setState(() => donateAmount = value.toInt());
                },
              ),
              Text(
                '将获得 ${(donateAmount * 0.1).toInt()} 贡献度',
                style: const TextStyle(color: Colors.green),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('捐献'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      if (player.spiritStones < donateAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('灵石不足')),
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
              '捐献成功！获得 ${donateResult['contribution']} 贡献度',
            ),
          ),
        );
        
        await _loadTreasury();
        await _refreshGuildInfo();
        await _loadContributionRanking();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('捐献失败')),
        );
      }
    }
  }

  /// 退出工会
  Future<void> _leaveGuild() async {
    if (_isLeader) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('会长不能退出工会，请先转让会长或解散工会')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出工会'),
        content: const Text('确定要退出工会吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('确定退出'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.leaveGuild(_guild!.guildId);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已退出工会')),
        );
        Navigator.pop(context, true); // 返回并刷新
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('退出失败')),
        );
      }
    }
  }
}
