/// 在线玩家模型
/// 用于地图多人系统，表示其他在线玩家
class OnlinePlayer {
  final String playerId;
  final String playerName;
  final int level;
  double x;
  double y;
  double targetX;
  double targetY;
  final String? avatarUrl;
  final DateTime lastUpdate;

  // Animation states
  bool isMoving;
  bool isAttacking;
  DateTime? attackAnimStart;

  OnlinePlayer({
    required this.playerId,
    required this.playerName,
    required this.level,
    required this.x,
    required this.y,
    double? targetX,
    double? targetY,
    this.avatarUrl,
    DateTime? lastUpdate,
    this.isMoving = false,
    this.isAttacking = false,
    this.attackAnimStart,
  }) : lastUpdate = lastUpdate ?? DateTime.now(),
       targetX = targetX ?? x,
       targetY = targetY ?? y;

  /// 从JSON创建
  factory OnlinePlayer.fromJson(Map<String, dynamic> json) {
    return OnlinePlayer(
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String,
      level: json['level'] as int? ?? 1,
      x: (json['position']?['x'] ?? json['x'] ?? 0.0).toDouble(),
      y: (json['position']?['y'] ?? json['y'] ?? 0.0).toDouble(),
      avatarUrl: json['avatarUrl'] as String?,
      lastUpdate: json['lastUpdate'] != null
          ? DateTime.parse(json['lastUpdate'] as String)
          : DateTime.now(),
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'playerName': playerName,
      'level': level,
      'position': {
        'x': x,
        'y': y,
      },
      'avatarUrl': avatarUrl,
      'lastUpdate': lastUpdate.toIso8601String(),
    };
  }

  /// 更新目标位置（用于插值）
  void updateTargetPosition(double newX, double newY) {
    targetX = newX;
    targetY = newY;
    isMoving = true;
  }

  /// 插值移动到目标位置
  void interpolatePosition(double deltaTime) {
    if (!isMoving) return;

    const speed = 5.0; // 插值速度
    final dx = targetX - x;
    final dy = targetY - y;
    final distance = (dx * dx + dy * dy);

    if (distance < 0.1) {
      // 到达目标
      x = targetX;
      y = targetY;
      isMoving = false;
    } else {
      // 插值移动
      final moveAmount = speed * deltaTime;
      final distanceSqrt = distance;
      x += dx * moveAmount / distanceSqrt;
      y += dy * moveAmount / distanceSqrt;
    }
  }

  /// 复制并更新位置
  OnlinePlayer copyWithPosition(double newX, double newY) {
    return OnlinePlayer(
      playerId: playerId,
      playerName: playerName,
      level: level,
      x: newX,
      y: newY,
      avatarUrl: avatarUrl,
      lastUpdate: DateTime.now(),
    );
  }

  /// 计算与另一个位置的距离
  double distanceTo(double otherX, double otherY) {
    final dx = x - otherX;
    final dy = y - otherY;
    return (dx * dx + dy * dy).abs();
  }

  @override
  String toString() {
    return 'OnlinePlayer(id: $playerId, name: $playerName, level: $level, pos: ($x, $y))';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OnlinePlayer && other.playerId == playerId;
  }

  @override
  int get hashCode => playerId.hashCode;
}
