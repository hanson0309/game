import 'package:flutter/material.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';

class HealthManaBar extends StatelessWidget {
  final Player player;
  final GameProvider gameProvider;

  const HealthManaBar({
    super.key,
    required this.player,
    required this.gameProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.6),
            Colors.black.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _buildBar(
            '生命',
            player.currentHealth,
            player.actualMaxHealth,
            Colors.red,
            Colors.red.withValues(alpha: 0.2),
            Icons.favorite,
          ),
          const SizedBox(height: 8),
          _buildBar(
            '法力',
            player.currentMana,
            player.actualMaxMana,
            Colors.blue,
            Colors.blue.withValues(alpha: 0.2),
            Icons.water_drop,
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    String label,
    double current,
    double max,
    Color color,
    Color backgroundColor,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${current.toInt()}/${max.toInt()}',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: (current / max).clamp(0.0, 1.0),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
