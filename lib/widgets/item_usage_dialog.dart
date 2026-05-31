import 'package:flutter/material.dart';
import '../providers/game_provider.dart';
import '../widgets/floating_notification.dart';
import '../l10n/app_localizations.dart';

class ItemUsageDialog extends StatefulWidget {
  final String itemName;
  final GameProvider gameProvider;

  const ItemUsageDialog({
    super.key,
    required this.itemName,
    required this.gameProvider,
  });

  static void show(BuildContext context, String itemName, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final maxCount = gameProvider.getItemCount(itemName);
    if (maxCount <= 0) {
      FloatingNotification.showError(
        context,
        l10n.item_usage_insufficient(itemName),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ItemUsageDialog(
          itemName: itemName,
          gameProvider: gameProvider,
        );
      },
    );
  }

  @override
  State<ItemUsageDialog> createState() => _ItemUsageDialogState();
}

class _ItemUsageDialogState extends State<ItemUsageDialog> {
  int selectedCount = 1;

  @override
  Widget build(BuildContext context) {
    final maxCount = widget.gameProvider.getItemCount(widget.itemName);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 320,
        constraints: const BoxConstraints(
          maxHeight: 600,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2a2a3a),
              Color(0xFF1a1a2a),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.blue.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTitle(),
                const SizedBox(height: 20),
                _buildInventoryCount(maxCount),
                const SizedBox(height: 20),
                _buildCountSelector(maxCount),
                const SizedBox(height: 20),
                _buildEffectPreview(),
                const SizedBox(height: 24),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.withOpacity(0.2), Colors.purple.withOpacity(0.2)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getItemIcon(widget.itemName),
            color: _getItemColor(widget.itemName),
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            l10n.item_usage_title(widget.itemName),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryCount(int maxCount) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Text(
            l10n.item_usage_current_count(maxCount),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountSelector(int maxCount) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.1),
            Colors.purple.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            l10n.item_usage_selected_count(selectedCount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.blue,
              inactiveTrackColor: Colors.grey.withOpacity(0.3),
              thumbColor: Colors.blue,
              overlayColor: Colors.blue.withOpacity(0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              trackHeight: 6,
            ),
            child: Slider(
              value: selectedCount.toDouble(),
              min: 1,
              max: maxCount.toDouble(),
              divisions: maxCount > 1 ? maxCount - 1 : null,
              onChanged: (double value) {
                setState(() {
                  selectedCount = value.round();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectPreview() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getItemColor(widget.itemName).withOpacity(0.15),
            _getItemColor(widget.itemName).withOpacity(0.08),
            Colors.black.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getItemColor(widget.itemName).withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _getItemColor(widget.itemName).withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getItemColor(widget.itemName).withOpacity(0.3),
                      _getItemColor(widget.itemName).withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getItemColor(widget.itemName).withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: _getItemColor(widget.itemName),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.item_usage_effect_label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getItemColor(widget.itemName).withOpacity(0.2),
                  _getItemColor(widget.itemName).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getItemColor(widget.itemName).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getItemIcon(widget.itemName),
                  color: _getItemColor(widget.itemName),
                  size: 18,
                ),
                const SizedBox(width: 8),
                _getItemEffectDescription(widget.itemName, selectedCount),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Colors.grey.withOpacity(0.3),
                  Colors.grey.withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: Colors.grey.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.of(context).pop(),
                child: Center(
                  child: Text(
                    l10n.item_usage_button_cancel,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  _getItemColor(widget.itemName).withOpacity(0.8),
                  _getItemColor(widget.itemName).withOpacity(0.6),
                ],
              ),
              border: Border.all(
                color: _getItemColor(widget.itemName),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getItemColor(widget.itemName).withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmUseItem();
                },
                child: Center(
                  child: Text(
                    l10n.item_usage_button_confirm,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmUseItem() {
    final l10n = AppLocalizations.of(context)!;
    int successCount = 0;

    for (int i = 0; i < selectedCount; i++) {
      final success = widget.gameProvider.useItem(widget.itemName);
      if (success) {
        successCount++;
      } else {
        break;
      }
    }

    if (successCount > 0) {
      FloatingNotification.showSuccess(
        context,
        l10n.item_usage_success(successCount, widget.itemName),
      );
    } else {
      FloatingNotification.showError(
        context,
        l10n.item_usage_failed(widget.itemName),
      );
    }
  }

  Widget _getItemEffectDescription(String itemName, int count) {
    final l10n = AppLocalizations.of(context)!;
    String effect = '';
    Color color = Colors.white70;

    switch (itemName) {
      case '疗伤丹':
        effect = l10n.item_effect_healing_pill(100 * count);
        color = Colors.red;
        break;
      case '回灵丹':
        effect = l10n.item_effect_mana_pill(80 * count);
        color = Colors.blue;
        break;
      case '经验丹':
        effect = l10n.item_effect_exp_pill(50 * count);
        color = Colors.yellow;
        break;
      default:
        effect = l10n.item_effect_unknown;
    }

    return Text(
      effect,
      style: TextStyle(color: color, fontSize: 14),
      textAlign: TextAlign.center,
    );
  }

  IconData _getItemIcon(String itemName) {
    switch (itemName) {
      case '疗伤丹':
        return Icons.healing;
      case '回灵丹':
        return Icons.water_drop;
      case '经验丹':
        return Icons.star;
      case '灵石':
        return Icons.diamond;
      case '基础修炼手册':
        return Icons.menu_book;
      default:
        return Icons.help;
    }
  }

  Color _getItemColor(String itemName) {
    switch (itemName) {
      case '疗伤丹':
        return Colors.red;
      case '回灵丹':
        return Colors.blue;
      case '经验丹':
        return Colors.yellow;
      case '灵石':
        return Colors.amber;
      case '基础修炼手册':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
