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

  // All material definitions
  static const List<MaterialItem> allMaterials = [
    // Beast type - Common
    MaterialItem(
      id: 'beast_hide',
      name: 'Beast Hide',
      description: 'Beast fur, can be used to craft leather armor',
      rarity: ItemRarity.common,
      sellPrice: 5,
      iconPath: 'assets/items/materials/beast_hide.png',
    ),
    MaterialItem(
      id: 'beast_bone',
      name: 'Beast Bone',
      description: 'Beast bones, can be used to craft weapons and accessories',
      rarity: ItemRarity.common,
      sellPrice: 8,
      iconPath: 'assets/items/materials/beast_bone.png',
    ),
    MaterialItem(
      id: 'beast_fang',
      name: 'Beast Fang',
      description: 'Beast fangs, can be used to craft offensive equipment',
      rarity: ItemRarity.uncommon,
      sellPrice: 12,
      iconPath: 'assets/items/materials/beast_fang.png',
    ),

    // Beast type - Fine
    MaterialItem(
      id: 'beast_blood',
      name: 'Beast Blood Essence',
      description: 'Blood essence of high-level beasts, contains powerful energy',
      rarity: ItemRarity.rare,
      sellPrice: 50,
      iconPath: 'assets/items/materials/beast_blood.png',
    ),
    MaterialItem(
      id: 'beast_core',
      name: 'Beast Core',
      description: 'Core formed from beast cultivation, extremely precious',
      rarity: ItemRarity.epic,
      sellPrice: 100,
      iconPath: 'assets/items/materials/beast_core.png',
    ),

    // Demon type
    MaterialItem(
      id: 'magic_crystal',
      name: 'Magic Crystal',
      description: 'Crystallization of demon power, can be used to craft magic equipment',
      rarity: ItemRarity.rare,
      sellPrice: 60,
      iconPath: 'assets/items/materials/magic_crystal.png',
    ),
    MaterialItem(
      id: 'demon_core',
      name: 'Demon Core',
      description: 'Core energy of demons, contains powerful magic',
      rarity: ItemRarity.epic,
      sellPrice: 120,
      iconPath: 'assets/items/materials/demon_core.png',
    ),
    MaterialItem(
      id: 'shadow_essence',
      name: 'Shadow Essence',
      description: 'Pure shadow energy, extremely rare',
      rarity: ItemRarity.legendary,
      sellPrice: 200,
      iconPath: 'assets/items/materials/shadow_essence.png',
    ),

    // Cultivator type
    MaterialItem(
      id: 'spirit_herbs',
      name: 'Spirit Herbs',
      description: 'Herbs containing spiritual energy, can be used to craft support equipment',
      rarity: ItemRarity.uncommon,
      sellPrice: 15,
      iconPath: 'assets/items/materials/spirit_herbs.png',
    ),
    MaterialItem(
      id: 'pill_fragment',
      name: 'Pill Fragment',
      description: 'Broken pill fragments, still retain medicinal power',
      rarity: ItemRarity.rare,
      sellPrice: 40,
      iconPath: 'assets/items/materials/pill_fragment.png',
    ),
    MaterialItem(
      id: 'technique_fragment',
      name: 'Technique Fragment',
      description: 'Remnant pages recording techniques, contain cultivation insights',
      rarity: ItemRarity.epic,
      sellPrice: 150,
      iconPath: 'assets/items/materials/technique_fragment.png',
    ),

    // Spirit type
    MaterialItem(
      id: 'spirit_stone_fragment',
      name: 'Spirit Stone Fragment',
      description: 'Spirit stone fragments, still contain weak spiritual energy',
      rarity: ItemRarity.common,
      sellPrice: 10,
      iconPath: 'assets/items/materials/spirit_stone_fragment.png',
    ),
    MaterialItem(
      id: 'elemental_essence',
      name: 'Elemental Essence',
      description: 'Pure elemental energy, can be used to craft elemental equipment',
      rarity: ItemRarity.rare,
      sellPrice: 70,
      iconPath: 'assets/items/materials/elemental_essence.png',
    ),
    MaterialItem(
      id: 'soul_crystal',
      name: 'Soul Crystal',
      description: 'Crystallization of soul energy, extremely rare',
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
