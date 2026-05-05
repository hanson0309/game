import 'package:flutter_test/flutter_test.dart';
import 'package:xiuxian/utils/game_icons.dart';

void main() {
  group('GameIcons', () {
    test('装备图标映射测试', () {
      // 测试武器
      expect(GameIcons.getIconPath('木剑'), 'assets/equipment/weapons/wooden_sword.png');
      expect(GameIcons.getIconPath('铁剑'), 'assets/equipment/weapons/Iron_sword.png');
      expect(GameIcons.getIconPath('钢刀'), 'assets/equipment/weapons/knife.png');
      expect(GameIcons.getIconPath('法杖'), 'assets/equipment/weapons/staff.png');

      // 测试防具
      expect(GameIcons.getIconPath('布甲'), 'assets/equipment/armor/cloth_armor.png');
      expect(GameIcons.getIconPath('皮甲'), 'assets/equipment/armor/leather_armor.png');
      expect(GameIcons.getIconPath('钢甲'), 'assets/equipment/armor/iron_armor.png');

      // 测试饰品
      expect(GameIcons.getIconPath('青铜戒指'), 'assets/equipment/accessories/bronze_ring.png');
      expect(GameIcons.getIconPath('灵力戒指'), 'assets/equipment/accessories/spirit_ring.png');
      expect(GameIcons.getIconPath('玉石项链'), 'assets/equipment/accessories/jade_necklace.png');
    });

    test('消耗品图标映射测试', () {
      expect(GameIcons.getIconPath('疗伤丹'), 'assets/items/consumables/life_potion.png');
      expect(GameIcons.getIconPath('回灵丹'), 'assets/items/consumables/mana_potion.png');
      expect(GameIcons.getIconPath('经验丹'), 'assets/items/consumables/advanced_potion.png');
    });

    test('材料图标映射测试', () {
      expect(GameIcons.getIconPath('灵草'), 'assets/items/materials/spirit_herbs.png');
    });

    test('属性图标映射测试', () {
      expect(GameIcons.getAttributeIcon('attack'), 'assets/attributes/attack.png');
      expect(GameIcons.getAttributeIcon('defense'), 'assets/attributes/defense.png');
      expect(GameIcons.getAttributeIcon('health'), 'assets/attributes/health.png');
      expect(GameIcons.getAttributeIcon('mana'), 'assets/attributes/bana.png');
    });

    test('未知物品返回 null', () {
      expect(GameIcons.getIconPath('不存在的物品'), null);
      expect(GameIcons.getAttributeIcon('unknown'), null);
    });
  });
}
