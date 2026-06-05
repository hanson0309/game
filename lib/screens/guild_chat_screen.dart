import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../models/guild.dart';
import '../theme/app_theme.dart';

/// 工会聊天界面
class GuildChatScreen extends StatefulWidget {
  final Guild guild;

  const GuildChatScreen({super.key, required this.guild});

  @override
  State<GuildChatScreen> createState() => _GuildChatScreenState();
}

class _GuildChatScreenState extends State<GuildChatScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<Map<String, dynamic>> _messages = [];
  Timer? _refreshTimer;
  bool _isLoading = false;
  bool _isSending = false;
  SocketService? _socketService;
  bool _useRealtime = true; // 是否使用实时通信
  String? _playerId;
  String? _playerName;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }
  
  Future<void> _initializeChat() async {
    // 获取玩家信息
    _playerId = await _apiService.getCloudPlayerId();
    _playerName = await _apiService.getPlayerName();
    
    // 加载历史消息
    await _loadMessages();
    
    // 尝试连接Socket.IO
    if (mounted) {
      _socketService = Provider.of<SocketService>(context, listen: false);
      
      if (_socketService!.isConnected) {
        _setupRealtimeChat();
      } else {
        // Socket未连接，使用轮询降级方案
        _useRealtime = false;
        _startPolling();
      }
    }
  }
  
  void _setupRealtimeChat() {
    if (_socketService == null || _playerId == null || _playerName == null) {
      _startPolling();
      return;
    }
    
    debugPrint('✅ 使用Socket.IO实时聊天');
    _useRealtime = true;
    
    // 设置消息接收回调
    _socketService!.onNewGuildMessage = (message) {
      if (mounted) {
        _addMessageIfNew(message);
        _scrollToBottom();
      }
    };
    
    // 设置错误回调
    _socketService!.onError = (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error, style: AppTextStyles.body),
            backgroundColor: AppColors.flameRed,
          ),
        );
      }
    };
    
    // 加入工会聊天室
    _socketService!.joinGuildChat(
      widget.guild.guildId,
      _playerId!,
      _playerName!,
    );
  }
  
  void _startPolling() {
    debugPrint('⚠️ Socket未连接，使用HTTP轮询');
    _useRealtime = false;
    // 每5秒自动刷新消息
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _loadMessages(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    
    // 离开工会聊天室
    if (_useRealtime && _socketService != null) {
      _socketService!.leaveGuildChat(widget.guild.guildId);
      _socketService!.onNewGuildMessage = null;
      _socketService!.onError = null;
    }
    
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() => _isLoading = true);
    }

    final messages = await _apiService.getChatMessages(widget.guild.guildId);
    
    if (mounted) {
      setState(() {
        _messages = messages;
        _isLoading = false;
      });
      
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }
  
  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isSending = true);

    try {
      final savedMessage = await _apiService.sendChatMessage(widget.guild.guildId, message);
      if (!mounted) return;

      if (savedMessage != null) {
        _messageController.clear();
        if (savedMessage['_refreshAfterSend'] == true) {
          await _loadMessages(silent: true);
        } else {
          _addMessageIfNew(savedMessage);
          _scrollToBottom();

          if (_useRealtime && _socketService != null && _socketService!.isConnected) {
            _socketService!.broadcastGuildMessage(widget.guild.guildId, savedMessage);
          }
        }
      } else if (_sendWithSocketFallback(message)) {
        _messageController.clear();
      } else {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.guild_chat_send_failed, style: AppTextStyles.body),
              backgroundColor: AppColors.flameRed,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  bool _sendWithSocketFallback(String message) {
    if (_useRealtime && _socketService != null && _socketService!.isConnected) {
      debugPrint('HTTP guild chat send failed, falling back to Socket.IO');
      _socketService!.sendGuildMessage(widget.guild.guildId, message);
      return true;
    }

    return false;
  }

  void _addMessageIfNew(Map<String, dynamic> message) {
    final messageId = message['messageId']?.toString();
    final alreadyExists = messageId != null &&
        _messages.any((existing) => existing['messageId']?.toString() == messageId);

    if (alreadyExists) return;

    setState(() {
      _messages.add(message);
    });
  }

  String _formatTime(dynamic timestamp) {
    final l10n = AppLocalizations.of(context)!;
    try {
      DateTime time;
      if (timestamp is String) {
        time = DateTime.parse(timestamp);
      } else {
        return '';
      }

      final now = DateTime.now();
      final diff = now.difference(time);

      if (diff.inMinutes < 1) {
        return l10n.guild_chat_time_just_now;
      } else if (diff.inHours < 1) {
        return l10n.guild_chat_time_minutes_ago(diff.inMinutes);
      } else if (diff.inDays < 1) {
        return l10n.guild_chat_time_hours_ago(diff.inHours);
      } else {
        return '${time.month}/${time.day} ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(l10n.guild_chat_title(widget.guild.name), style: AppTextStyles.h3),
            SizedBox(width: AppSpacing.xs),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _useRealtime && _socketService?.isConnected == true
                    ? AppColors.jadeGreen
                    : AppColors.goldPrimary,
                borderRadius: AppRadius.label,
              ),
              child: Text(
                _useRealtime && _socketService?.isConnected == true
                    ? l10n.guild_chat_status_realtime
                    : l10n.guild_chat_status_polling,
                style: AppTextStyles.small.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryMid,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryMid.withValues(alpha: 0.3),
              AppColors.primaryDark,
            ],
          ),
        ),
        child: Column(
          children: [
            // 聊天记录区域
            Expanded(
              child: _isLoading && _messages.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: AppColors.textSecondary.withValues(alpha: 0.5),
                              ),
                              SizedBox(height: AppSpacing.md),
                              Text(
                                l10n.guild_chat_empty_title,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.guild_chat_empty_hint,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => _loadMessages(),
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: EdgeInsets.all(AppSpacing.md),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];
                              return _buildMessageBubble(message);
                            },
                          ),
                        ),
            ),
            
            // 输入区域
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.8),
                border: Border(
                  top: BorderSide(
                    color: AppColors.goldPrimary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      enabled: !_isSending,
                      maxLength: 200,
                      style: AppTextStyles.body,
                      decoration: InputDecoration(
                        hintText: l10n.guild_chat_input_hint,
                        hintStyle: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                        ),
                        filled: true,
                        fillColor: AppColors.primaryMid.withValues(alpha: 0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        counterText: '',
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.goldPrimary,
                          AppColors.goldLight,
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldPrimary.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: _isSending ? null : _sendMessage,
                      icon: _isSending
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryDark,
                                ),
                              ),
                            )
                          : Icon(Icons.send, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final l10n = AppLocalizations.of(context)!;
    final playerName = message['playerName'] ?? l10n.guild_chat_unknown_player;
    final content = message['message'] ?? '';
    final timestamp = message['timestamp'];
    final timeStr = _formatTime(timestamp);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 玩家名字和时间
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.goldPrimary.withValues(alpha: 0.3),
                      AppColors.goldLight.withValues(alpha: 0.3),
                    ],
                  ),
                  borderRadius: AppRadius.label,
                ),
                child: Text(
                  playerName,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.goldPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                timeStr,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),

          // 消息内容
          Container(
            padding: EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryMid.withValues(alpha: 0.5),
              borderRadius: AppRadius.card,
              border: Border.all(
                color: AppColors.goldPrimary.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Text(
              content,
              style: AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}
