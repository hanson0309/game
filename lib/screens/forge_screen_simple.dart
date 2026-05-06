import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/game_provider.dart';
import '../services/crafting_service.dart';
import '../models/crafting_recipe.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../widgets/floating_notification.dart';
import '../utils/game_icons.dart';

class ForgeScreenSimple extends StatefulWidget {
  const ForgeScreenSimple({super.key});

  @override
  State<ForgeScreenSimple> createState() => _ForgeScreenSimpleState();
}

class _ForgeScreenSimpleState extends State<ForgeScreenSimple> {
  CraftingRecipe? _selectedRecipe;
  bool _isCrafting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final player = gameProvider.player;
        if (player == null) {
          return Scaffold(
            backgroundColor: AppColors.inkDark,
            appBar: AppBar(
              title: Text('🔨 ${l10n.forge_title}', style: AppTextStyles.h2),
              backgroundColor: AppColors.inkMid,
            ),
            body: Center(child: Text(l10n.forge_loading, style: AppTextStyles.body)),
          );
        }

        final craftingService = CraftingService();
        craftingService.initializeRecipes(player.level);
        final recipes = craftingService.availableRecipes;

        // 按等级分组
        final groupedRecipes = <String, List<CraftingRecipe>>{
          l10n.forge_realm_qi_refining: recipes.where((r) => r.playerLevelRequired <= 1).toList(),
          l10n.forge_realm_foundation: recipes.where((r) => r.playerLevelRequired == 2).toList(),
          l10n.forge_realm_golden_core: recipes.where((r) => r.playerLevelRequired >= 3).toList(),
        };

        return Scaffold(
          backgroundColor: AppColors.inkDark,
          appBar: AppBar(
            title: Row(
              children: [
                Icon(Icons.construction, color: AppColors.goldPrimary),
                SizedBox(width: AppSpacing.sm),
                Text(l10n.forge_title, style: AppTextStyles.h2),
              ],
            ),
            backgroundColor: AppColors.inkMid,
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isSmallScreen = constraints.maxWidth < 600;

              if (isSmallScreen) {
                // 手机布局：单列，点击后全屏显示详情
                return _selectedRecipe == null
                    ? _buildRecipeList(context, groupedRecipes, player, isSmallScreen)
                    : _buildCraftingDetailFullScreen(context, player, gameProvider);
              } else {
                // 平板/桌面布局：左右分栏
                return Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildRecipeList(context, groupedRecipes, player, isSmallScreen),
                    ),
                    Expanded(
                      flex: 2,
                      child: _selectedRecipe == null
                          ? _buildEmptyState(context)
                          : _buildCraftingDetail(context, player, gameProvider),
                    ),
                  ],
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildRecipeList(BuildContext context, Map<String, List<CraftingRecipe>> groupedRecipes, Player player, bool isSmallScreen) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: AppColors.primaryMid,
      child: ListView(
        padding: AppSpacing.paddingMd,
        children: groupedRecipes.entries.map((entry) {
          if (entry.value.isEmpty) return SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  entry.key,
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.goldPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...entry.value.map((recipe) {
                final canCraft = player.hasMaterials(recipe.materials) &&
                    player.spiritStones >= recipe.spiritStoneCost;
                final isSelected = _selectedRecipe?.id == recipe.id;

                return Container(
                  margin: EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [
                              AppColors.goldPrimary.withValues(alpha: 0.3),
                              AppColors.goldPrimary.withValues(alpha: 0.1),
                            ],
                          )
                        : null,
                    color: isSelected ? null : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.goldPrimary
                          : canCraft
                              ? Colors.green.withValues(alpha: 0.3)
                              : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => setState(() => _selectedRecipe = recipe),
                      child: Padding(
                        padding: AppSpacing.paddingMd,
                        child: Row(
                          children: [
                            Icon(
                              canCraft ? Icons.check_circle : Icons.cancel,
                              color: canCraft ? Colors.green : Colors.grey,
                              size: 24,
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipe.name,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    l10n.forge_success_rate((recipe.successRate * 100).toInt()),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: _getSuccessRateColor(recipe.successRate),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              l10n.forge_spirit_stones(recipe.spiritStoneCost),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.goldPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: AppSpacing.md),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCraftingDetailFullScreen(BuildContext context, Player player, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final recipe = _selectedRecipe!;
    final canCraft = player.hasMaterials(recipe.materials) &&
        player.spiritStones >= recipe.spiritStoneCost;

    return Container(
      color: AppColors.primaryDark,
      child: Column(
        children: [
          // 顶部返回按钮
          Container(
            color: AppColors.primaryMid,
            padding: AppSpacing.paddingMd,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () => setState(() => _selectedRecipe = null),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    recipe.name,
                    style: AppTextStyles.h2.copyWith(
                      color: AppColors.goldPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: Column(
                children: [
                  // 装备图标
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      gradient: RadialGradient(
                        colors: [
                          AppColors.goldPrimary.withValues(alpha: 0.3),
                          AppColors.goldPrimary.withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.goldPrimary.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: recipe.name != null && GameIcons.equipment.containsKey(recipe.name)
                          ? Image.asset(
                              GameIcons.equipment[recipe.name]!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.shield,
                                  size: 60,
                                  color: AppColors.goldPrimary,
                                );
                              },
                            )
                          : Icon(
                              Icons.shield,
                              size: 60,
                              color: AppColors.goldPrimary,
                            ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // 材料需求
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.forge_materials_required,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  ...recipe.materials.entries.map((entry) {
                    final materialId = entry.key;
                    final materialName = _getMaterialName(materialId);
                    final has = player.getMaterialCount(materialId);
                    final need = entry.value;
                    final enough = has >= need;

                    return Container(
                      margin: EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: AppSpacing.paddingSm,
                      decoration: BoxDecoration(
                        color: AppColors.primaryMid,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: enough
                              ? Colors.green.withValues(alpha: 0.3)
                              : Colors.red.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            enough ? Icons.check_circle : Icons.cancel,
                            color: enough ? Colors.green : Colors.red,
                            size: 16,
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              materialName,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '$has/$need',
                            style: AppTextStyles.body.copyWith(
                              color: enough ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  SizedBox(height: AppSpacing.md),

                  // 灵石消耗
                  Container(
                    padding: AppSpacing.paddingSm,
                    decoration: BoxDecoration(
                      color: AppColors.primaryMid,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.diamond, color: AppColors.goldPrimary, size: 20),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.forge_spirit_stone_cost,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Spacer(),
                        Text(
                          '${recipe.spiritStoneCost}',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.goldPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.md),

                  // 成功率
                  Container(
                    padding: AppSpacing.paddingSm,
                    decoration: BoxDecoration(
                      color: _getSuccessRateColor(recipe.successRate).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: _getSuccessRateColor(recipe.successRate).withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.trending_up,
                          color: _getSuccessRateColor(recipe.successRate),
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.forge_success_rate((recipe.successRate * 100).toInt()),
                          style: AppTextStyles.body.copyWith(
                            color: _getSuccessRateColor(recipe.successRate),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.lg),

                  // 锻造按钮
                  if (_isCrafting)
                    Container(
                      padding: AppSpacing.paddingMd,
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: AppColors.goldPrimary),
                          SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.forge_crafting,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.goldPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        onPressed: canCraft
                            ? () => _handleCraft(context, CraftingService(), gameProvider)
                            : null,
                        text: canCraft ? l10n.forge_button_start : l10n.forge_button_insufficient,
                        type: canCraft ? AppButtonType.primary : AppButtonType.secondary,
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

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: AppColors.primaryDark,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app,
              size: 64,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              l10n.forge_select_recipe,
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCraftingDetail(BuildContext context, Player player, GameProvider gameProvider) {
    final l10n = AppLocalizations.of(context)!;
    final recipe = _selectedRecipe!;
    final canCraft = player.hasMaterials(recipe.materials) &&
        player.spiritStones >= recipe.spiritStoneCost;

    return Container(
      color: AppColors.primaryDark,
      padding: AppSpacing.paddingLg,
      child: Column(
        children: [
          // 装备名称
          Text(
            recipe.name,
            style: AppTextStyles.h2.copyWith(
              color: AppColors.goldPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: AppSpacing.lg),

          // 装备图标
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              gradient: RadialGradient(
                colors: [
                  AppColors.goldPrimary.withValues(alpha: 0.3),
                  AppColors.goldPrimary.withValues(alpha: 0.1),
                ],
              ),
              border: Border.all(
                color: AppColors.goldPrimary.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: recipe.name != null && GameIcons.equipment.containsKey(recipe.name)
                  ? Image.asset(
                      GameIcons.equipment[recipe.name]!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.shield,
                          size: 60,
                          color: AppColors.goldPrimary,
                        );
                      },
                    )
                  : Icon(
                      Icons.shield,
                      size: 60,
                      color: AppColors.goldPrimary,
                    ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 材料需求
                  Text(
                    l10n.forge_materials_required,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  ...recipe.materials.entries.map((entry) {
                    final materialId = entry.key;
                    final materialName = _getMaterialName(materialId);
                    final has = player.getMaterialCount(materialId);
                    final need = entry.value;
                    final enough = has >= need;

                    return Container(
                      margin: EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: AppSpacing.paddingSm,
                      decoration: BoxDecoration(
                        color: AppColors.primaryMid,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: enough
                              ? Colors.green.withValues(alpha: 0.3)
                              : Colors.red.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            enough ? Icons.check_circle : Icons.cancel,
                            color: enough ? Colors.green : Colors.red,
                            size: 16,
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              materialName,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '$has/$need',
                            style: AppTextStyles.body.copyWith(
                              color: enough ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  SizedBox(height: AppSpacing.md),

                  // 灵石消耗
                  Container(
                    padding: AppSpacing.paddingSm,
                    decoration: BoxDecoration(
                      color: AppColors.primaryMid,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.diamond, color: AppColors.goldPrimary, size: 20),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.forge_spirit_stone_cost,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Spacer(),
                        Text(
                          '${recipe.spiritStoneCost}',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.goldPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.md),

                  // 成功率
                  Container(
                    padding: AppSpacing.paddingSm,
                    decoration: BoxDecoration(
                      color: _getSuccessRateColor(recipe.successRate).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: _getSuccessRateColor(recipe.successRate).withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.trending_up,
                          color: _getSuccessRateColor(recipe.successRate),
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.forge_success_rate((recipe.successRate * 100).toInt()),
                          style: AppTextStyles.body.copyWith(
                            color: _getSuccessRateColor(recipe.successRate),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: AppSpacing.md),

          // 锻造按钮
          if (_isCrafting)
            Container(
              padding: AppSpacing.paddingMd,
              child: Column(
                children: [
                  CircularProgressIndicator(color: AppColors.goldPrimary),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.forge_crafting,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.goldPrimary,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: AppButton(
                onPressed: canCraft
                    ? () => _handleCraft(context, CraftingService(), gameProvider)
                    : null,
                text: canCraft ? l10n.forge_button_start : l10n.forge_button_insufficient,
                type: canCraft ? AppButtonType.primary : AppButtonType.secondary,
              ),
            ),
        ],
      ),
    );
  }

  Color _getSuccessRateColor(double rate) {
    if (rate >= 1.0) return Colors.green;
    if (rate >= 0.9) return Colors.yellow;
    if (rate >= 0.8) return Colors.orange;
    return Colors.red;
  }

  String _getMaterialName(String materialId) {
    final l10n = AppLocalizations.of(context)!;
    final materialNames = {
      'beast_hide': l10n.forge_material_beast_hide,
      'beast_bone': l10n.forge_material_beast_bone,
      'beast_fang': l10n.forge_material_beast_fang,
      'beast_blood': l10n.forge_material_beast_blood,
      'beast_core': l10n.forge_material_beast_core,
      'magic_crystal': l10n.forge_material_magic_crystal,
      'demon_core': l10n.forge_material_demon_core,
      'shadow_essence': l10n.forge_material_shadow_essence,
      'spirit_herbs': l10n.forge_material_spirit_herbs,
      'pill_fragment': l10n.forge_material_pill_fragment,
      'technique_fragment': l10n.forge_material_technique_fragment,
      'spirit_stone_fragment': l10n.forge_material_spirit_stone_fragment,
      'elemental_essence': l10n.forge_material_elemental_essence,
      'soul_crystal': l10n.forge_material_soul_crystal,
    };
    return materialNames[materialId] ?? materialId;
  }

  Future<void> _handleCraft(BuildContext context, CraftingService service, GameProvider gameProvider) async {
    if (_selectedRecipe == null || _isCrafting) return;
    final player = gameProvider.player;
    if (player == null) return;

    setState(() => _isCrafting = true);
    await Future.delayed(const Duration(seconds: 2));

    final result = await service.craft(_selectedRecipe!, player);

    if (!mounted) return;
    setState(() => _isCrafting = false);

    if (result.type == CraftingResultType.success || result.type == CraftingResultType.critical) {
      FloatingNotification.showSuccess(context, result.message);
      if (result.equipment != null) {
        gameProvider.globalInventory.add(result.equipment!);
      }
    } else {
      FloatingNotification.showWarning(context, result.message);
    }

    gameProvider.notifyListeners();
  }
}
