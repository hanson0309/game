import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/guild.dart';
import '../services/api_service.dart';
import '../providers/game_provider.dart';
import 'guild_detail_screen.dart';

/// 工会界面
class GuildScreen extends StatefulWidget {
  const GuildScreen({super.key});

  @override
  State<GuildScreen> createState() => _GuildScreenState();
}

class _GuildScreenState extends State<GuildScreen> with SingleTickerProviderStateMixin {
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
    _tabController = TabController(length: 3, vsync: this);
    _loadMyGuild();
    _loadGuildRanking();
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
      setState(() {
        _myGuild = guild;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '加载失败: $e';
        _isLoading = false;
      });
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
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '搜索失败: $e';
        _isSearching = false;
      });
    }
  }

  /// 创建工会对话框
  Future<void> _showCreateGuildDialog() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    
    if (player == null) return;

    const int createCost = 1000;
    if (player.spiritStones < createCost) {
      _showMessage('灵石不足！创建工会需要 $createCost 灵石');
      return;
    }

    final TextEditingController nameController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建工会'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('创建工会需要消耗 $createCost 灵石'),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: '工会名称',
                hintText: '请输入工会名称',
                border: OutlineInputBorder(),
              ),
              maxLength: 20,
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
            child: const Text('创建'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      setState(() => _isLoading = true);

      final syncSuccess = await _apiService.syncPlayerToCloud(
        playerName: player.name,
        level: player.level,
        power: (player.actualAttack + player.actualDefense + player.actualMaxHealth / 10).toInt(),
      );

      if (!syncSuccess) {
        setState(() => _isLoading = false);
        _showMessage('同步玩家数据失败，请检查网络连接');
        return;
      }

      final guild = await _apiService.createGuild(nameController.text.trim());
      
      setState(() => _isLoading = false);

      if (guild != null) {
        player.spiritStones -= createCost;
        await gameProvider.saveGameData();
        
        setState(() => _myGuild = guild);
        _showMessage('工会创建成功！');
        _tabController.animateTo(0);
      } else {
        _showMessage('创建工会失败，请重试');
      }
    }
  }

  /// 加入工会（直接加入）
  Future<void> _joinGuild(Guild guild) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('加入工会'),
        content: Text('确定要直接加入 ${guild.name} 吗？'),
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

    if (confirmed == true) {
      setState(() => _isLoading = true);

      final success = await _apiService.joinGuild(guild.guildId);

      setState(() => _isLoading = false);

      if (success) {
        _showMessage('加入工会成功！');
        await _loadMyGuild();
        _tabController.animateTo(0);
      } else {
        _showMessage('加入工会失败，请重试');
      }
    }
  }

  /// 申请加入工会
  Future<void> _applyToGuild(Guild guild) async {
    final TextEditingController messageController = TextEditingController();
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('申请加入工会'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('工会：${guild.name}'),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                labelText: '申请留言（可选）',
                hintText: '向会长介绍一下自己吧',
                border: OutlineInputBorder(),
              ),
              maxLength: 100,
              maxLines: 3,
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
            child: const Text('提交申请'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // TODO: 这里需要后端支持申请功能
      // 暂时显示提示信息
      _showMessage('申请已提交！请等待会长审核\n（此功能需要后端支持，暂时使用直接加入）');
      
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
    if (_myGuild == null) return;

    final playerId = await _apiService.getCloudPlayerId();
    if (playerId == null) return;

    // 检查是否是会长
    if (_myGuild!.isLeader(playerId)) {
      _showMessage('会长不能退出工会，请先转让会长或解散工会');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出工会'),
        content: Text('确定要退出 ${_myGuild!.name} 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('退出'),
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
        _showMessage('已退出工会');
      } else {
        _showMessage('退出工会失败，请重试');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('工会'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '我的工会'),
            Tab(text: '搜索工会'),
            Tab(text: '排行榜'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyGuildTab(),
          _buildSearchTab(),
          _buildRankingTab(),
        ],
      ),
    );
  }

  /// 我的工会标签页
  Widget _buildMyGuildTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMyGuild,
              child: const Text('重试'),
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
            const Icon(Icons.groups_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('你还没有加入工会', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showCreateGuildDialog,
              icon: const Icon(Icons.add),
              label: const Text('创建工会'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _tabController.animateTo(1),
              child: const Text('搜索并加入工会'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield, size: 80, color: Colors.amber),
          const SizedBox(height: 16),
          Text('工会: ${_myGuild!.name}', style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          Text('等级 ${_myGuild!.level} | 成员 ${_myGuild!.memberCount}/${_myGuild!.maxMembers}'),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openGuildDetail(_myGuild!),
            icon: const Icon(Icons.info),
            label: const Text('查看详情'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _leaveGuild,
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            label: const Text('退出工会', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// 打开工会详情
  Future<void> _openGuildDetail(Guild guild) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GuildDetailScreen(guild: guild),
      ),
    );
    
    if (result == true) {
      await _loadMyGuild();
    }
  }

  /// 搜索工会标签页
  Widget _buildSearchTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: '搜索工会',
                    hintText: '输入工会名称',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _searchGuilds(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _searchGuilds,
                child: const Text('搜索'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isSearching
              ? const Center(child: CircularProgressIndicator())
              : _searchResults.isEmpty
                  ? const Center(child: Text('暂无结果，试试搜索其他工会'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final guild = _searchResults[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            child: Row(
                              children: [
                                const Icon(Icons.shield, size: 40, color: Colors.amber),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        guild.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '等级 ${guild.level} | 成员 ${guild.memberCount}/${guild.maxMembers}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        '总战力: ${guild.stats.totalPower}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // 如果玩家已经加入工会，显示"已加入"标签
                                _myGuild != null
                                    ? const Chip(
                                        label: Text('已加入'),
                                        backgroundColor: Colors.green,
                                      )
                                    // 如果工会已满，显示"已满"标签
                                    : guild.isFull
                                        ? const Chip(
                                            label: Text('已满'),
                                            backgroundColor: Colors.grey,
                                          )
                                        // 否则显示"加入"和"申请"按钮
                                        : Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 70,
                                                height: 30,
                                                child: TextButton(
                                                  onPressed: () => _joinGuild(guild),
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: Colors.transparent,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(20),
                                                      side: BorderSide(
                                                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                                                        width: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  child: const Text('加入', style: TextStyle(fontSize: 12)),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              SizedBox(
                                                width: 70,
                                                height: 30,
                                                child: TextButton(
                                                  onPressed: () => _applyToGuild(guild),
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: Colors.transparent,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(20),
                                                      side: BorderSide(
                                                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                                                        width: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  child: const Text('申请', style: TextStyle(fontSize: 12)),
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
        ),
      ],
    );
  }

  /// 排行榜标签页
  Widget _buildRankingTab() {
    return RefreshIndicator(
      onRefresh: _loadGuildRanking,
      child: _guildRanking.isEmpty
          ? const Center(child: Text('暂无数据'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _guildRanking.length,
              itemBuilder: (context, index) {
                final guild = _guildRanking[index];
                final rank = guild['rank'];
                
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
                    title: Text(guild['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('会长: ${guild['leaderName']}'),
                        Text('等级 ${guild['level']} | 成员 ${guild['memberCount']}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          '总战力',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          guild['totalPower'].toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
