import '../core/assets.dart';

enum RegionId { coastal, coral, misty, deep, archipelago }

enum BuoyId { standard, deep, treasure, guard }

enum ItemKind { fish, rareFish, resource, chest, artifact }

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.sprite,
    required this.kind,
    required this.space,
    required this.value,
    required this.rarity,
    this.liftNeed = 0,
  });

  final String id;
  final String name;
  final String sprite;
  final ItemKind kind;
  final int space;
  final int value;
  final int rarity;
  final int liftNeed;
}

class RegionDef {
  const RegionDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.background,
    required this.unlockGold,
    required this.unlockBoat,
    required this.danger,
    required this.fog,
  });

  final RegionId id;
  final String name;
  final String subtitle;
  final String background;
  final int unlockGold;
  final int unlockBoat;
  final int danger;
  final bool fog;
}

class QuestDef {
  const QuestDef({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.gold,
    required this.gems,
    this.daily = false,
  });

  final String id;
  final String title;
  final String kind;
  final int target;
  final int gold;
  final int gems;
  final bool daily;
}

class CaughtStack {
  CaughtStack(this.item, this.count);
  final CatalogItem item;
  int count;
  int get space => item.space * count;
  int get value => item.value * count;
}

const catalog = <CatalogItem>[
  CatalogItem(id: 'fish_blue_tang', name: 'Blue Tang', sprite: '${Assets.sprites}/fish_blue_tang.png', kind: ItemKind.fish, space: 1, value: 12, rarity: 1),
  CatalogItem(id: 'fish_clown', name: 'Clownfish', sprite: '${Assets.sprites}/fish_clown.png', kind: ItemKind.fish, space: 1, value: 14, rarity: 1),
  CatalogItem(id: 'fish_tuna', name: 'Silver Runner', sprite: '${Assets.sprites}/fish_tuna.png', kind: ItemKind.fish, space: 1, value: 16, rarity: 1),
  CatalogItem(id: 'fish_yellow_tang', name: 'Sun Tang', sprite: '${Assets.sprites}/fish_yellow_tang.png', kind: ItemKind.fish, space: 1, value: 15, rarity: 1),
  CatalogItem(id: 'fish_stripe', name: 'Reef Angel', sprite: '${Assets.sprites}/fish_stripe.png', kind: ItemKind.fish, space: 1, value: 18, rarity: 1),
  CatalogItem(id: 'fish_puffer', name: 'Balloon Puffer', sprite: '${Assets.sprites}/fish_puffer.png', kind: ItemKind.fish, space: 1, value: 20, rarity: 1),
  CatalogItem(id: 'fish_barracuda', name: 'Green Lance', sprite: '${Assets.sprites}/fish_barracuda.png', kind: ItemKind.fish, space: 1, value: 22, rarity: 2),
  CatalogItem(id: 'fish_purple', name: 'Violet Sail', sprite: '${Assets.sprites}/fish_purple.png', kind: ItemKind.fish, space: 1, value: 24, rarity: 2),
  CatalogItem(id: 'fish_cosmic', name: 'Cosmic Angler', sprite: '${Assets.sprites}/fish_cosmic.png', kind: ItemKind.rareFish, space: 2, value: 70, rarity: 3),
  CatalogItem(id: 'fish_golden', name: 'Golden Dragonfish', sprite: '${Assets.sprites}/fish_golden.png', kind: ItemKind.rareFish, space: 2, value: 90, rarity: 3),
  CatalogItem(id: 'fish_crystal', name: 'Crystal Shardfish', sprite: '${Assets.sprites}/fish_crystal.png', kind: ItemKind.rareFish, space: 2, value: 85, rarity: 3),
  CatalogItem(id: 'fish_runic', name: 'Runic Guardfish', sprite: '${Assets.sprites}/fish_runic.png', kind: ItemKind.rareFish, space: 2, value: 95, rarity: 4),
  CatalogItem(id: 'res_pearl', name: 'Pearl Clam', sprite: '${Assets.sprites}/res_pearl.png', kind: ItemKind.resource, space: 1, value: 28, rarity: 2),
  CatalogItem(id: 'res_shell', name: 'Turquoise Conch', sprite: '${Assets.sprites}/res_shell.png', kind: ItemKind.resource, space: 1, value: 22, rarity: 1),
  CatalogItem(id: 'res_crystal', name: 'Tide Crystal', sprite: '${Assets.sprites}/res_crystal.png', kind: ItemKind.resource, space: 1, value: 40, rarity: 3),
  CatalogItem(id: 'res_coral', name: 'Living Coral', sprite: '${Assets.sprites}/res_coral.png', kind: ItemKind.resource, space: 1, value: 26, rarity: 2),
  CatalogItem(id: 'chest_wood', name: 'Wooden Chest', sprite: '${Assets.sprites}/chest_wood.png', kind: ItemKind.chest, space: 3, value: 80, rarity: 2, liftNeed: 0),
  CatalogItem(id: 'chest_nautical', name: 'Nautical Chest', sprite: '${Assets.sprites}/chest_nautical.png', kind: ItemKind.chest, space: 3, value: 110, rarity: 2, liftNeed: 1),
  CatalogItem(id: 'chest_royal', name: 'Royal Chest', sprite: '${Assets.sprites}/chest_royal.png', kind: ItemKind.chest, space: 5, value: 180, rarity: 3, liftNeed: 2),
  CatalogItem(id: 'chest_sunken', name: 'Sunken Chest', sprite: '${Assets.sprites}/chest_sunken.png', kind: ItemKind.chest, space: 5, value: 220, rarity: 4, liftNeed: 2),
  CatalogItem(id: 'chest_golden', name: 'Golden Chest', sprite: '${Assets.sprites}/chest_golden.png', kind: ItemKind.chest, space: 5, value: 320, rarity: 4, liftNeed: 3),
  CatalogItem(id: 'artifact_compass', name: 'Golden Compass', sprite: '${Assets.sprites}/artifact_compass.png', kind: ItemKind.artifact, space: 3, value: 140, rarity: 3),
  CatalogItem(id: 'artifact_idol', name: 'Sea Idol', sprite: '${Assets.sprites}/artifact_idol.png', kind: ItemKind.artifact, space: 3, value: 160, rarity: 3),
  CatalogItem(id: 'artifact_chalice', name: 'Tide Chalice', sprite: '${Assets.sprites}/artifact_chalice.png', kind: ItemKind.artifact, space: 3, value: 170, rarity: 4),
  CatalogItem(id: 'artifact_medallion', name: 'Ocean Medallion', sprite: '${Assets.sprites}/artifact_medallion.png', kind: ItemKind.artifact, space: 3, value: 150, rarity: 3),
  CatalogItem(id: 'artifact_ancient', name: 'Ancient Relic', sprite: '${Assets.sprites}/artifact_ancient.png', kind: ItemKind.artifact, space: 3, value: 260, rarity: 4),
];

CatalogItem? itemById(String id) {
  for (final c in catalog) {
    if (c.id == id) return c;
  }
  return null;
}

const regions = <RegionDef>[
  RegionDef(
    id: RegionId.coastal,
    name: 'Coastal Waters',
    subtitle: 'Calm shallows, easy catches, light treasure.',
    background: Assets.bgCoastal,
    unlockGold: 0,
    unlockBoat: 1,
    danger: 1,
    fog: false,
  ),
  RegionDef(
    id: RegionId.coral,
    name: 'Coral Reef',
    subtitle: 'Bright corals hide rare fish and pearls.',
    background: Assets.bgCoral,
    unlockGold: 500,
    unlockBoat: 1,
    danger: 2,
    fog: false,
  ),
  RegionDef(
    id: RegionId.misty,
    name: 'Misty Waters',
    subtitle: 'Fog conceals riches — and teeth.',
    background: Assets.bgDeep,
    unlockGold: 1000,
    unlockBoat: 2,
    danger: 3,
    fog: true,
  ),
  RegionDef(
    id: RegionId.deep,
    name: 'Deep Ocean',
    subtitle: 'Abyss light, heavy chests, hungry beasts.',
    background: Assets.bgDeep,
    unlockGold: 2500,
    unlockBoat: 3,
    danger: 4,
    fog: false,
  ),
  RegionDef(
    id: RegionId.archipelago,
    name: 'Sunken Archipelago',
    subtitle: 'Lost ruins, relics, and a giant guardian.',
    background: Assets.bgArchipelago,
    unlockGold: 5000,
    unlockBoat: 4,
    danger: 5,
    fog: false,
  ),
];

RegionDef regionOf(RegionId id) => regions.firstWhere((r) => r.id == id);

int regionIndex(RegionId id) => regions.indexWhere((r) => r.id == id);

RegionDef? previousRegion(RegionId id) {
  final i = regionIndex(id);
  if (i <= 0) return null;
  return regions[i - 1];
}

RegionDef? nextRegion(RegionId id) {
  final i = regionIndex(id);
  if (i < 0 || i + 1 >= regions.length) return null;
  return regions[i + 1];
}

const dailyQuests = <QuestDef>[
  QuestDef(id: 'd_fish', title: 'Catch 12 fish', kind: 'fish', target: 12, gold: 40, gems: 0, daily: true),
  QuestDef(id: 'd_zone', title: 'Create 3 fishing zones', kind: 'zone', target: 3, gold: 30, gems: 0, daily: true),
  QuestDef(id: 'd_chest', title: 'Lift 2 chests', kind: 'chest', target: 2, gold: 50, gems: 1, daily: true),
];

const mainQuests = <QuestDef>[
  QuestDef(id: 'm_fish50', title: 'Catch 50 fish', kind: 'fish', target: 50, gold: 200, gems: 2),
  QuestDef(id: 'm_coral', title: 'Explore the Coral Reef', kind: 'region_coral', target: 1, gold: 120, gems: 1),
  QuestDef(id: 'm_rare', title: 'Catch 8 rare fish', kind: 'rare', target: 8, gold: 260, gems: 3),
  QuestDef(id: 'm_monster', title: 'Survive 3 monster clashes', kind: 'monster', target: 3, gold: 180, gems: 2),
  QuestDef(id: 'm_boat', title: 'Reach Boat Level 3', kind: 'boat3', target: 1, gold: 300, gems: 3),
  QuestDef(id: 'm_relic', title: 'Bring an ancient relic home', kind: 'relic', target: 1, gold: 400, gems: 5),
];

const holdCaps = [10, 16, 24, 32];
const durabilityCaps = [3, 4, 5, 6];
const speedValues = [1.0, 1.25, 1.5, 1.8];

const boatUpgradeCost = [0, 280, 900, 2200];
const statCosts = [0, 160, 420, 880];
const buoyUnlockCost = [0, 450, 750, 1300];
const netCosts = [0, 320, 960];
const regionUnlockGold = [0, 500, 1000, 2500, 5000];

class MonsterDef {
  const MonsterDef(this.id, this.name, this.sprite);
  final String id;
  final String name;
  final String sprite;
}

const monsters = <MonsterDef>[
  MonsterDef('monster_angler', 'Abyss Angler', '${Assets.sprites}/monster_angler.png'),
  MonsterDef('monster_crab', 'Armored Crab', '${Assets.sprites}/monster_crab.png'),
  MonsterDef('monster_kraken', 'Reef Kraken', '${Assets.sprites}/monster_kraken.png'),
  MonsterDef('monster_eel', 'Spike Eel', '${Assets.sprites}/monster_eel.png'),
  MonsterDef('monster_serpent', 'Tide Serpent', '${Assets.sprites}/monster_serpent.png'),
  MonsterDef('monster_turtle', 'War Turtle', '${Assets.sprites}/monster_turtle.png'),
  MonsterDef('monster_spiny', 'Spiny Reaper', '${Assets.sprites}/monster_spiny.png'),
  MonsterDef('monster_octopus', 'Gilded Octopus', '${Assets.sprites}/monster_octopus.png'),
];
