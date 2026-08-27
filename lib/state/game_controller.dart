import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/audio.dart';
import '../models/models.dart';

class GameController extends ChangeNotifier {
  GameController();

  int gold = 120;
  int gems = 4;
  int boatLevel = 1;
  int holdLevel = 1;
  int speedLevel = 1;
  int durabilityLevel = 1;
  int liftLevel = 1;
  int netLevel = 1;
  final Map<BuoyId, int> buoyLevel = {
    BuoyId.standard: 1,
    BuoyId.deep: 0,
    BuoyId.treasure: 0,
    BuoyId.guard: 0,
  };
  final Set<RegionId> unlocked = {RegionId.coastal};
  final Set<RegionId> completed = {};
  final Map<String, int> collected = {};
  final Map<String, int> bestRegionGold = {};
  final Map<String, int> questProgress = {};
  final Set<String> questClaimed = {};
  String dailyStamp = '';
  bool askedNotifications = false;
  int fishCaughtTotal = 0;
  int rareCaughtTotal = 0;
  int chestsLifted = 0;
  int zonesMade = 0;
  int monstersFaced = 0;
  int starsTotal = 0;
  int catchGoldTotal = 0;

  int get holdCap => holdCaps[(holdLevel - 1).clamp(0, 3)];
  int get maxHp => durabilityCaps[(durabilityLevel - 1).clamp(0, 3)];
  double get speed => speedValues[(speedLevel - 1).clamp(0, 3)];

  String boatSprite() {
    if (boatLevel >= 4) return 'assets/sprites/boat_3.png';
    if (boatLevel == 3) return 'assets/sprites/boat_3.png';
    if (boatLevel == 2) return 'assets/sprites/boat_2.png';
    return 'assets/sprites/boat_main.png';
  }

  bool regionOpen(RegionId id) => catchGoldTotal >= regionOf(id).unlockGold;

  bool canUnlock(RegionDef r) => regionOpen(r.id);

  void _refreshUnlocks() {
    for (final r in regions) {
      if (catchGoldTotal >= r.unlockGold) unlocked.add(r.id);
    }
  }

  void _openFollowing(RegionId id) {
    final first = !completed.contains(id);
    completed.add(id);
    if (first) {
      bumpQuest('region_${id.name}', 1);
      if (id == RegionId.coral) bumpQuest('region_coral', 1);
    }
  }

  void unlockRegion(RegionDef r) {
    if (!regionOpen(r.id)) return;
    unlocked.add(r.id);
    _save();
  }

  bool spend(int amount) {
    if (gold < amount) return false;
    gold -= amount;
    _save();
    return true;
  }

  void addGold(int amount) {
    gold += amount;
    _save();
  }

  void addGems(int amount) {
    gems += amount;
    _save();
  }

  void recordHaul(List<CaughtStack> haul, RegionId region, int stars) {
    var g = 0;
    for (final s in haul) {
      g += s.value;
      collected[s.item.id] = (collected[s.item.id] ?? 0) + s.count;
      if (s.item.kind == ItemKind.fish) {
        fishCaughtTotal += s.count;
        bumpQuest('fish', s.count);
      }
      if (s.item.kind == ItemKind.rareFish) {
        rareCaughtTotal += s.count;
        bumpQuest('rare', s.count);
        bumpQuest('fish', s.count);
      }
      if (s.item.kind == ItemKind.chest) {
        chestsLifted += s.count;
        bumpQuest('chest', s.count);
      }
      if (s.item.id == 'artifact_ancient') bumpQuest('relic', s.count);
    }
    gold += g;
    catchGoldTotal += g;
    gems += stars >= 3 ? 1 : 0;
    starsTotal += stars;
    final key = region.name;
    bestRegionGold[key] = (bestRegionGold[key] ?? 0) < g ? g : (bestRegionGold[key] ?? 0);
    _openFollowing(region);
    _refreshUnlocks();
    _save();
  }

  void noteZone() {
    zonesMade++;
    bumpQuest('zone', 1);
    _save();
  }

  void noteMonster() {
    monstersFaced++;
    bumpQuest('monster', 1);
    _save();
  }

  void bumpQuest(String kind, int n) {
    questProgress[kind] = (questProgress[kind] ?? 0) + n;
  }

  int progressOf(QuestDef q) {
    if (q.kind == 'boat3') return boatLevel >= 3 ? 1 : 0;
    return (questProgress[q.kind] ?? 0).clamp(0, q.target);
  }

  bool canClaim(QuestDef q) => progressOf(q) >= q.target && !questClaimed.contains(q.id);

  void claim(QuestDef q) {
    if (!canClaim(q)) return;
    gold += q.gold;
    gems += q.gems;
    questClaimed.add(q.id);
    _save();
  }

  bool upgradeBoat() {
    if (boatLevel >= 4) return false;
    final cost = boatUpgradeCost[boatLevel];
    if (!spend(cost)) return false;
    boatLevel++;
    if (holdLevel < boatLevel) holdLevel = boatLevel;
    if (boatLevel >= 3) bumpQuest('boat3', 1);
    AudioHub.I.play('Ocean_Fortune_sounds_assets/Boat_Upgrade_asset.mp3');
    _save();
    return true;
  }

  bool upgradeStat(String which) {
    int level;
    switch (which) {
      case 'hold':
        level = holdLevel;
        break;
      case 'speed':
        level = speedLevel;
        break;
      case 'durability':
        level = durabilityLevel;
        break;
      case 'lift':
        level = liftLevel;
        break;
      default:
        return false;
    }
    if (level >= 4) return false;
    final cost = statCosts[level];
    if (!spend(cost)) return false;
    switch (which) {
      case 'hold':
        holdLevel++;
        break;
      case 'speed':
        speedLevel++;
        break;
      case 'durability':
        durabilityLevel++;
        break;
      case 'lift':
        liftLevel++;
        break;
    }
    AudioHub.I.play('Ocean_Fortune_sounds_assets/Boat_Upgrade_asset.mp3');
    _save();
    return true;
  }

  bool unlockBuoy(BuoyId id) {
    if ((buoyLevel[id] ?? 0) > 0) return false;
    final cost = buoyUnlockCost[id.index];
    if (!spend(cost)) return false;
    buoyLevel[id] = 1;
    AudioHub.I.play('Ocean_Fortune_sounds_assets/Boat_Upgrade_asset.mp3');
    _save();
    return true;
  }

  bool upgradeBuoy(BuoyId id) {
    final lv = buoyLevel[id] ?? 0;
    if (lv <= 0 || lv >= 3) return false;
    final cost = 280 * lv;
    if (!spend(cost)) return false;
    buoyLevel[id] = lv + 1;
    _save();
    return true;
  }

  bool upgradeNet() {
    if (netLevel >= 3) return false;
    final cost = netCosts[netLevel];
    if (!spend(cost)) return false;
    netLevel++;
    AudioHub.I.play('Ocean_Fortune_sounds_assets/Boat_Upgrade_asset.mp3');
    _save();
    return true;
  }

  int collectedCount() => collected.values.fold(0, (a, b) => a + (b > 0 ? 1 : 0));

  void setAskedNotifications() {
    askedNotifications = true;
    _save();
  }

  void applySettings({bool? music, bool? sfx, bool? vibrate}) {
    if (music != null) AudioHub.I.music = music;
    if (sfx != null) AudioHub.I.sfx = sfx;
    if (vibrate != null) AudioHub.I.vibrate = vibrate;
    _save();
  }

  void _ensureDaily() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (dailyStamp == today) return;
    dailyStamp = today;
    for (final q in dailyQuests) {
      questClaimed.remove(q.id);
      questProgress[q.kind] = 0;
    }
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('of_save');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        gold = m['gold'] ?? gold;
        gems = m['gems'] ?? gems;
        boatLevel = m['boat'] ?? 1;
        holdLevel = m['hold'] ?? 1;
        speedLevel = m['speed'] ?? 1;
        durabilityLevel = m['dur'] ?? 1;
        liftLevel = m['lift'] ?? 1;
        netLevel = m['net'] ?? 1;
        askedNotifications = m['notif'] ?? false;
        fishCaughtTotal = m['fish'] ?? 0;
        rareCaughtTotal = m['rare'] ?? 0;
        chestsLifted = m['chests'] ?? 0;
        zonesMade = m['zones'] ?? 0;
        monstersFaced = m['mon'] ?? 0;
        starsTotal = m['stars'] ?? 0;
        catchGoldTotal = m['catchGold'] ?? 0;
        dailyStamp = m['day'] ?? '';
        AudioHub.I.music = m['music'] ?? true;
        AudioHub.I.sfx = m['sfx'] ?? true;
        AudioHub.I.vibrate = m['vib'] ?? true;
        final buoys = (m['buoys'] as Map?)?.cast<String, dynamic>() ?? {};
        for (final id in BuoyId.values) {
          buoyLevel[id] = buoys[id.name] ?? (id == BuoyId.standard ? 1 : 0);
        }
        unlocked
          ..clear()
          ..addAll(((m['regions'] as List?) ?? ['coastal']).map((e) => RegionId.values.firstWhere((r) => r.name == e)));
        collected
          ..clear()
          ..addAll(((m['col'] as Map?) ?? {}).map((k, v) => MapEntry('$k', v as int)));
        bestRegionGold
          ..clear()
          ..addAll(((m['best'] as Map?) ?? {}).map((k, v) => MapEntry('$k', v as int)));
        completed
          ..clear()
          ..addAll(
            ((m['cleared'] as List?) ?? [])
                .map((e) => '$e')
                .where((e) => RegionId.values.any((r) => r.name == e))
                .map((e) => RegionId.values.firstWhere((r) => r.name == e)),
          );
        if (completed.isEmpty) {
          for (final r in regions) {
            if ((bestRegionGold[r.id.name] ?? 0) > 0) completed.add(r.id);
          }
        }
        if (catchGoldTotal <= 0) {
          var reconstructed = 0;
          for (final e in collected.entries) {
            final item = itemById(e.key);
            if (item != null) reconstructed += item.value * e.value;
          }
          catchGoldTotal = reconstructed;
        }
        unlocked
          ..clear()
          ..add(RegionId.coastal);
        _refreshUnlocks();
        questProgress
          ..clear()
          ..addAll(((m['qp'] as Map?) ?? {}).map((k, v) => MapEntry('$k', v as int)));
        questClaimed
          ..clear()
          ..addAll(((m['qc'] as List?) ?? []).map((e) => '$e'));
      } catch (_) {}
    }
    _ensureDaily();
    notifyListeners();
  }

  Future<void> _save() async {
    _ensureDaily();
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(
      'of_save',
      jsonEncode({
        'gold': gold,
        'gems': gems,
        'boat': boatLevel,
        'hold': holdLevel,
        'speed': speedLevel,
        'dur': durabilityLevel,
        'lift': liftLevel,
        'net': netLevel,
        'notif': askedNotifications,
        'fish': fishCaughtTotal,
        'rare': rareCaughtTotal,
        'chests': chestsLifted,
        'zones': zonesMade,
        'mon': monstersFaced,
        'stars': starsTotal,
        'catchGold': catchGoldTotal,
        'day': dailyStamp,
        'music': AudioHub.I.music,
        'sfx': AudioHub.I.sfx,
        'vib': AudioHub.I.vibrate,
        'buoys': {for (final e in buoyLevel.entries) e.key.name: e.value},
        'regions': unlocked.map((e) => e.name).toList(),
        'cleared': completed.map((e) => e.name).toList(),
        'col': collected,
        'best': bestRegionGold,
        'qp': questProgress,
        'qc': questClaimed.toList(),
      }),
    );
  }
}
