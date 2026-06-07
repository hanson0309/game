import 'package:flutter_test/flutter_test.dart';
import 'package:xiuxian/models/online_player.dart';

void main() {
  group('OnlinePlayer interpolation', () {
    test('moves toward the target using real distance', () {
      final player = OnlinePlayer(
        playerId: 'remote-1',
        playerName: 'Remote',
        level: 1,
        x: 0,
        y: 0,
      );

      player.updateTargetPosition(100, 0);
      player.interpolatePosition(0.1);

      expect(player.x, closeTo(30, 0.001));
      expect(player.y, closeTo(0, 0.001));
      expect(player.isMoving, isTrue);
    });

    test('snaps to the target without overshooting', () {
      final player = OnlinePlayer(
        playerId: 'remote-1',
        playerName: 'Remote',
        level: 1,
        x: 0,
        y: 0,
      );

      player.updateTargetPosition(20, 0);
      player.interpolatePosition(1);

      expect(player.x, closeTo(20, 0.001));
      expect(player.y, closeTo(0, 0.001));
      expect(player.isMoving, isFalse);
    });
  });
}
