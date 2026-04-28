import 'package:json_annotation/json_annotation.dart';
import 'shop.dart';

part 'material_item.g.dart';

@JsonSerializable()
class MaterialItem {
  final String id;
  final String name;
  final String description;
  @JsonKey(unknownEnumValue: ItemRarity.common)
  final ItemRarity rarity;
  final int sellPrice; // 回收价格
  final String? iconPath;

  const MaterialItem({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.sellPrice,
    this.iconPath,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) => _$MaterialItemFromJson(json);
  Map<String, dynamic> toJson() => _$MaterialItemToJson(this);

  // 所有材料定义
  static const List<MaterialItem> allMaterials = [
    // 妖兽类-普通
    MaterialItem(
      id: 'beast_hide',
      name: '兽皮',
      description: '妖兽的皮毛，可用于制作皮甲类装备',
      rarity: ItemRarity.common,
      sellPrice: 5,
      iconPath: 'assets/items/materials/beast_hide.png',
    ),
    MaterialItem(
      id: 'beast_bone',
      name: '兽骨',
      description: '妖兽的骨骼，可用于制作武器和饰品',
      rarity: ItemRarity.common,
      sellPrice: 8,
      iconPath: 'assets/items/materials/beast_bone.png',
    ),
    MaterialItem(
      id: 'beast_fang',
      name: '兽牙',
      description: '妖兽的尖牙，可用于制作攻击型装备',
      rarity: ItemRarity.uncommon,
      sellPrice: 12,
      iconPath: 'assets/items/materials/beast_fang.png',
    ),

    // 妖兽类-精良
    MaterialItem(
      id: 'beast_blood',
      name: '妖兽精血',
      description: '高级妖兽的精血，蕴含强大力量',
      rarity: ItemRarity.rare,
      sellPrice: 50,
      iconPath: 'assets/items/materials/beast_blood.png',
    ),
    MaterialItem(
      id: 'beast_core',
      name: '妖兽内丹',
      description: '妖兽修炼凝聚的内丹，极为珍贵',
      rarity: ItemRarity.epic,
      sellPrice: 100,
      iconPath: 'assets/items/materials/beast_core.png',
    ),

    // 魔族类
    MaterialItem(
      id: 'magic_crystal',
      name: '魔晶',
      description: '魔族力量的结晶，可用于制作法术装备',
      rarity: ItemRarity.rare,
      sellPrice: 60,
      iconPath: 'assets/items/materials/magic_crystal.png',
    ),
    MaterialItem(
      id: 'demon_core',
      name: '魔核',
      description: '魔族的核心能量，蕴含强大魔力',
      rarity: ItemRarity.epic,
      sellPrice: 120,
      iconPath: 'assets/items/materials/demon_core.png',
    ),
    MaterialItem(
      id: 'shadow_essence',
      name: '暗影精华',
      description: '纯粹的暗影能量，极为罕见',
      rarity: ItemRarity.legendary,
      sellPrice: 200,
      iconPath: 'assets/items/materials/shadow_essence.png',
    ),

    // 修炼者类
    MaterialItem(
      id: 'spirit_herbs',
      name: '灵草',
      description: '蕴含灵气的草药，可用于制作辅助装备',
      rarity: ItemRarity.uncommon,
      sellPrice: 15,
      iconPath: 'assets/items/materials/spirit_herbs.png',
    ),
    MaterialItem(
      id: 'pill_fragment',
      name: '丹药残片',
      description: '破碎的丹药碎片，仍有药力残留',
      rarity: ItemRarity.rare,
      sellPrice: 40,
      iconPath: 'assets/items/materials/pill_fragment.png',
    ),
    MaterialItem(
      id: 'technique_fragment',
      name: '功法碎片',
      description: '记载功法的残页，蕴含修炼感悟',
      rarity: ItemRarity.epic,
      sellPrice: 150,
      iconPath: 'assets/items/materials/technique_fragment.png',
    ),

    // 灵体类
    MaterialItem(
      id: 'spirit_stone_fragment',
      name: '灵石碎片',
      description: '灵石的碎片，仍有微弱灵气',
      rarity: ItemRarity.common,
      sellPrice: 10,
      iconPath: 'assets/items/materials/spirit_stone_fragment.png',
    ),
    MaterialItem(
      id: 'elemental_essence',
      name: '元素精华',
      description: '纯粹的元素能量，可用于制作元素装备',
      rarity: ItemRarity.rare,
      sellPrice: 70,
      iconPath: 'assets/items/materials/elemental_essence.png',
    ),
    MaterialItem(
      id: 'soul_crystal',
      name: '灵魂结晶',
      description: '灵魂能量的结晶，极为罕见',
      rarity: ItemRarity.legendary,
      sellPrice: 250,
      iconPath: 'assets/items/materials/soul_crystal.png',
    ),
  ];

  static MaterialItem? getMaterialById(String id) {
    try {
      return allMaterials.firstWhere((material) => material.id == id);
    } catch (e) {
      return null;
    }
  }
}
