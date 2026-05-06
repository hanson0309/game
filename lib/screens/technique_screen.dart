import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/technique.dart';
// import '../services/technique_service.dart'; // 临时注释掉，文件不存在
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_button.dart';
import '../utils/game_icons.dart';
import '../utils/technique_localizer.dart';

class TechniqueScreen extends StatefulWidget {
  const TechniqueScreen({super.key});

  @override
  State<TechniqueScreen> createState() => _TechniqueScreenState();
}

class _TechniqueScreenState extends State<TechniqueScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
      backgroundColor: AppColors.inkDark,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          l10n.technique_title,
          style: AppTextStyles.h1.copyWith(fontSize: 24),
        ),
        backgroundColor: AppColors.inkMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          indicatorWeight: 3,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.tab.copyWith(fontWeight: FontWeight.bold),
          unselectedLabelStyle: AppTextStyles.tab,
          tabs: [
            Tab(text: l10n.technique_tab_learned),
            Tab(text: l10n.technique_tab_available),
            Tab(text: l10n.technique_tab_shop),
          ],
        ),
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final player = gameProvider.player!;

          return TabBarView(
            controller: _tabController,
            children: [
              _buildLearnedTechniques(player),
              _buildAvailableTechniques(player, gameProvider),
              _buildTechniqueShop(player, gameProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLearnedTechniques(player) {
    final l10n = AppLocalizations.of(context)!;
    if (player.learnedTechniques.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: AppColors.textTertiary,
            ),
            AppSpacing.gapMd,
            Text(
              l10n.technique_empty_learned,
              style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
            ),
            AppSpacing.gapSm,
            Text(
              l10n.technique_empty_learned_hint,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: player.learnedTechniques.length,
      itemBuilder: (context, index) {
        final learnedTech = player.learnedTechniques[index];
        final technique = Technique.availableTechniques.firstWhere(
          (t) => t.id == learnedTech.techniqueId,
          orElse: () => Technique.availableTechniques.first,
        );
        return _buildTechniqueCard(technique, learnedTech);
      },
    );
  }

  Widget _buildTechniqueCard(Technique technique, LearnedTechnique? learnedTech) {
    final l10n = AppLocalizations.of(context)!;
    final rarityColor = _getTechniqueRarityColor(technique.rarity);
    final isLearned = learnedTech != null;
    final canUpgrade = isLearned && learnedTech.level < technique.maxLevel;
    final upgradeCost = isLearned ? (technique.baseCost * (technique.levelCostMultiplier * learnedTech.level)).toInt() : technique.baseCost;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: InkCardDecoration(
        borderOpacity: 0.4,
        blurRadius: 25,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showTechniqueDetails(technique),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: AppSpacing.paddingMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // 功法图标
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            rarityColor.withValues(alpha: 0.4),
                            rarityColor.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: AppRadius.radiusSm,
                        border: Border.all(
                          color: rarityColor.withValues(alpha: 0.5),
                          width: 2,
                        ),
                      ),
                      child: GameIcons.getIconPath(technique.name) != null
                          ? ClipRRect(
                              borderRadius: AppRadius.radiusSm,
                              child: Image.asset(
                                GameIcons.getIconPath(technique.name)!,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    _getTechniqueIcon(technique.type),
                                    color: rarityColor,
                                    size: 32,
                                  );
                                },
                              ),
                            )
                          : Icon(
                              _getTechniqueIcon(technique.type),
                              color: rarityColor,
                              size: 32,
                            ),
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TechniqueLocalizer.getTechniqueName(l10n, technique.id),
                            style: AppTextStyles.h3.copyWith(color: rarityColor),
                          ),
                          AppSpacing.gapXs,
                          Text(
                            TechniqueLocalizer.getTechniqueDescription(l10n, technique.id),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isLearned) ...[
                  AppSpacing.gapMd,
                  InkDivider(height: 1),
                  AppSpacing.gapMd,
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.technique_level_progress(learnedTech.level, technique.maxLevel),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.goldPrimary,
                              ),
                            ),
                            AppSpacing.gapXs,
                            Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.inkLight.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: learnedTech.level / technique.maxLevel,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: AppColors.gradientGoldCyan,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.hGapMd,
                      if (canUpgrade)
                        AppButton(
                          text: l10n.technique_button_upgrade(upgradeCost),
                          type: AppButtonType.primary,
                          size: AppButtonSize.small,
                          onPressed: () => _upgradeTechnique(technique.id),
                        )
                      else
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 24,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvailableTechniques(player, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final availableTechniques = Technique.availableTechniques
        .where((tech) => !player.hasLearnedTechnique(tech.id))
        .toList();

    if (availableTechniques.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: AppColors.success,
            ),
            AppSpacing.gapMd,
            Text(
              l10n.technique_all_learned,
              style: AppTextStyles.h3.copyWith(color: AppColors.success),
            ),
            AppSpacing.gapSm,
            Text(
              l10n.technique_all_learned_desc,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: availableTechniques.length,
      itemBuilder: (context, index) {
        final technique = availableTechniques[index];
        return _buildAvailableTechniqueCard(technique);
      },
    );
  }

  Widget _buildAvailableTechniqueCard(Technique technique) {
    final l10n = AppLocalizations.of(context)!;
    final rarityColor = _getTechniqueRarityColor(technique.rarity);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: RarityCard(
        rarity: _getTechniqueRarityName(technique.rarity),
        showGlow: true,
        onTap: () => _showTechniqueDetails(technique),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // 功法图标 - 如果有图片直接显示，否则显示带背景的图标
                GameIcons.getIconPath(technique.name) != null
                    ? ClipRRect(
                        borderRadius: AppRadius.radiusSm,
                        child: Image.asset(
                          GameIcons.getIconPath(technique.name)!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  colors: [
                                    rarityColor.withValues(alpha: 0.6),
                                    rarityColor.withValues(alpha: 0.2),
                                  ],
                                ),
                                borderRadius: AppRadius.radiusSm,
                              ),
                              child: Icon(
                                _getTechniqueIcon(technique.type),
                                color: rarityColor,
                                size: 32,
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              rarityColor.withValues(alpha: 0.6),
                              rarityColor.withValues(alpha: 0.2),
                            ],
                          ),
                          borderRadius: AppRadius.radiusSm,
                        ),
                        child: Icon(
                          _getTechniqueIcon(technique.type),
                          color: rarityColor,
                          size: 32,
                        ),
                      ),
                AppSpacing.hGapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TechniqueLocalizer.getTechniqueName(l10n, technique.id),
                        style: AppTextStyles.h3.copyWith(color: rarityColor),
                      ),
                      AppSpacing.gapXs,
                      Text(
                        TechniqueLocalizer.getTechniqueDescription(l10n, technique.id),
                        style: AppTextStyles.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapMd,
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: AppColors.goldPrimary,
                  size: 16,
                ),
                AppSpacing.hGapXs,
                Text(
                  l10n.technique_cost(technique.baseCost),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.goldPrimary,
                  ),
                ),
                const Spacer(),
                AppButton(
                  text: l10n.technique_button_learn(technique.baseCost),
                  type: AppButtonType.primary,
                  size: AppButtonSize.small,
                  onPressed: () => _learnTechnique(technique.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechniqueShop(player, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 资源显示
          Card(
            color: const Color(0xFF0f3460),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildResourceDisplay(
                    l10n.technique_resource_cultivation_points,
                    player.cultivationPoints.toString(),
                    Icons.star,
                    Colors.amber,
                  ),
                  _buildResourceDisplay(
                    l10n.technique_resource_spirit_stones,
                    player.spiritStones.toString(),
                    Icons.diamond,
                    Colors.blue,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 功法分类
          _buildTechniqueCategory(l10n.technique_category_cultivation, TechniqueType.cultivation, player),
          const SizedBox(height: 16),
          _buildTechniqueCategory(l10n.technique_category_combat, TechniqueType.combat, player),
          const SizedBox(height: 16),
          _buildTechniqueCategory(l10n.technique_category_support, TechniqueType.support, player),
        ],
      ),
    );
  }

  Widget _buildResourceDisplay(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTechniqueCategory(String title, TechniqueType type, player) {
    final l10n = AppLocalizations.of(context)!;
    final techniques = Technique.availableTechniques
        .where((tech) => tech.type == type)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        ...techniques.map((technique) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            color: const Color(0xFF2a2a3e),
            child: ListTile(
              title: Text(TechniqueLocalizer.getTechniqueName(l10n, technique.id), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TechniqueLocalizer.getTechniqueDescription(l10n, technique.id),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.technique_cost(technique.baseCost)} | ${_getTechniqueRarityName(technique.rarity)}',
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () => _learnTechnique(technique.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFe94560),
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.technique_button_learn(technique.baseCost)),
              ),
              onTap: () => _showTechniqueDetails(technique),
            ),
          ),
        )),
      ],
    );
  }

  void _learnTechnique(String techniqueId) {
    final l10n = AppLocalizations.of(context)!;
    final gameProvider = context.read<GameProvider>();
    final player = gameProvider.player!;

    if (player.learnTechnique(techniqueId)) {
      FloatingNotification.showSuccess(
        context,
        l10n.technique_learn_success(Technique.getTechniqueById(techniqueId)?.name ?? ''),
      );
      gameProvider.saveGameData();
    } else {
      FloatingNotification.showError(
        context,
        l10n.technique_learn_failed,
      );
    }
  }

  void _upgradeTechnique(String techniqueId) {
    final l10n = AppLocalizations.of(context)!;
    // 升级功法的逻辑
    FloatingNotification.showInfo(
      context,
      l10n.technique_upgrade_coming_soon,
    );
  }

  void _showTechniqueDetails(Technique technique) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2a2a3e),
          title: Text(
            TechniqueLocalizer.getTechniqueName(l10n, technique.id),
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                TechniqueLocalizer.getTechniqueDescription(l10n, technique.id),
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.technique_dialog_type(_getTechniqueTypeName(technique.type)),
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                l10n.technique_dialog_rarity(_getTechniqueRarityName(technique.rarity)),
                style: const TextStyle(color: Colors.orange),
              ),
              Text(
                l10n.technique_dialog_cost(technique.baseCost),
                style: const TextStyle(color: Colors.green),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.common_close, style: const TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _learnTechnique(technique.id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFe94560),
              ),
              child: Text(l10n.technique_button_learn(technique.baseCost)),
            ),
          ],
        );
      },
    );
  }

  String _getTechniqueTypeName(TechniqueType type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case TechniqueType.cultivation:
        return l10n.technique_type_cultivation;
      case TechniqueType.combat:
        return l10n.technique_type_combat;
      case TechniqueType.support:
        return l10n.technique_type_support;
    }
  }

  String _getTechniqueRarityName(TechniqueRarity rarity) {
    final l10n = AppLocalizations.of(context)!;
    switch (rarity) {
      case TechniqueRarity.common:
        return l10n.technique_rarity_common;
      case TechniqueRarity.rare:
        return l10n.technique_rarity_rare;
      case TechniqueRarity.epic:
        return l10n.technique_rarity_epic;
      case TechniqueRarity.legendary:
        return l10n.technique_rarity_legendary;
      case TechniqueRarity.mythic:
        return l10n.technique_rarity_mythic;
    }
  }

  Color _getTechniqueRarityColor(TechniqueRarity rarity) {
    switch (rarity) {
      case TechniqueRarity.common:
        return AppColors.rarityCommon;
      case TechniqueRarity.rare:
        return AppColors.rarityRare;
      case TechniqueRarity.epic:
        return AppColors.rarityEpic;
      case TechniqueRarity.legendary:
        return AppColors.rarityLegendary;
      case TechniqueRarity.mythic:
        return AppColors.rarityMythic;
    }
  }

  IconData _getTechniqueIcon(TechniqueType type) {
    switch (type) {
      case TechniqueType.cultivation:
        return Icons.self_improvement;
      case TechniqueType.combat:
        return Icons.flash_on;
      case TechniqueType.support:
        return Icons.healing;
    }
  }
}
