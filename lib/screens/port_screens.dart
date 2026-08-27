import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/audio.dart';
import '../core/nav.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/game_controller.dart';
import '../widgets/ui.dart';
import 'map_region.dart';

class PortScreen extends StatelessWidget {
  const PortScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgHarbor),
          const Vignette(dark: 0.2),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      const Expanded(child: TitleBanner('HARBOR')),
                      const SizedBox(width: 44),
                    ],
                  ),
                  const HudBar(),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Sprite(Assets.fisherman)),
                        Expanded(flex: 2, child: Sprite(context.watch<GameController>().boatSprite())),
                        Expanded(child: Sprite(Assets.npcs[3])),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _nav(context, 'BOAT', Icons.sailing, const BoatUpgradeScreen()),
                      _nav(context, 'GEAR', Icons.hardware, const EquipmentScreen()),
                      _nav(context, 'TASKS', Icons.flag, const TasksScreen()),
                      _nav(context, 'MAP', Icons.map, const MapScreen(), replace: true),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nav(BuildContext context, String label, IconData icon, Widget page, {bool replace = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: OceanButton(
          label: label,
          height: 48,
          fontSize: 15,
          icon: Icon(icon, color: Colors.white, size: 18),
          onTap: () {
            AudioHub.I.open();
            if (replace) {
              Navigator.pushReplacement(context, FadeRoute(page));
            } else {
              Navigator.push(context, FadeRoute(page));
            }
          },
        ),
      ),
    );
  }
}

class BoatUpgradeScreen extends StatelessWidget {
  const BoatUpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    return _UpgradeScaffold(
      title: 'BOAT YARD',
      child: Row(
        children: [
          Expanded(child: Sprite(g.boatSprite())),
          Expanded(
            child: OceanPanel(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Level ${g.boatLevel}', textAlign: TextAlign.center, style: Ocean.title.copyWith(fontSize: 22, color: Ocean.gold)),
                  const SizedBox(height: 4),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        _line('Hold', '${holdCaps[g.holdLevel - 1]}', g.holdLevel < 4 ? '${holdCaps[g.holdLevel]}' : 'MAX'),
                        _line('Speed', '${g.speedLevel}', g.speedLevel < 4 ? '${g.speedLevel + 1}' : 'MAX'),
                        _line('Hull', '${g.durabilityLevel}', g.durabilityLevel < 4 ? '${g.durabilityLevel + 1}' : 'MAX'),
                        _line('Lift', '${g.liftLevel}', g.liftLevel < 4 ? '${g.liftLevel + 1}' : 'MAX'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  OceanButton(
                    label: g.boatLevel >= 4 ? 'MAX LEVEL' : 'UPGRADE  ${boatUpgradeCost[g.boatLevel]}g',
                    height: 44,
                    fontSize: 18,
                    onTap: g.boatLevel >= 4
                        ? null
                        : () {
                            if (!g.upgradeBoat()) showGoldAlert(context);
                          },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String k, String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(k, style: Ocean.body.copyWith(fontSize: 16))),
          Text(a, style: Ocean.body.copyWith(color: Ocean.cyan, fontSize: 16)),
          const Icon(Icons.arrow_right_alt, color: Ocean.gold, size: 20),
          Text(b, style: Ocean.body.copyWith(color: Ocean.gold, fontSize: 16)),
        ],
      ),
    );
  }
}

class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    return _UpgradeScaffold(
      title: 'EQUIPMENT',
      child: Row(
        children: [
          Expanded(
            child: OceanPanel(
              child: ListView(
                children: [
                  _statTile(context, 'Hold Capacity', 'hold', g.holdLevel, Icons.inventory_2),
                  _statTile(context, 'Speed', 'speed', g.speedLevel, Icons.speed),
                  _statTile(context, 'Durability', 'durability', g.durabilityLevel, Icons.shield),
                  _statTile(context, 'Chest Lift', 'lift', g.liftLevel, Icons.unarchive),
                  const Divider(color: Colors.white24),
                  Text('Nets  •  Level ${g.netLevel}', style: Ocean.body.copyWith(color: Ocean.gold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Sprite(Assets.nets[g.netLevel - 1], height: 80),
                      const SizedBox(width: 12),
                      OceanButton(
                        label: g.netLevel >= 3 ? 'MAX' : 'UPGRADE  ${netCosts[g.netLevel]}g',
                        height: 42,
                        fontSize: 14,
                        onTap: g.netLevel >= 3
                            ? null
                            : () {
                                if (!g.upgradeNet()) showGoldAlert(context);
                              },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: BuoySelectPane()),
        ],
      ),
    );
  }

  Widget _statTile(BuildContext context, String name, String key, int lv, IconData icon) {
    final g = context.watch<GameController>();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Ocean.gold),
      title: Text('$name  Lv $lv', style: Ocean.body),
      trailing: OceanButton(
        label: lv >= 4 ? 'MAX' : '${statCosts[lv]}g',
        height: 36,
        fontSize: 13,
        width: 100,
        onTap: lv >= 4
            ? null
            : () {
                if (!g.upgradeStat(key)) showGoldAlert(context);
              },
      ),
    );
  }
}

class BuoySelectPane extends StatelessWidget {
  const BuoySelectPane({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    const names = ['Standard Buoy', 'Deep Buoy', 'Treasure Buoy', 'Guard Buoy'];
    const desc = [
      'Balanced catch zone marker.',
      'Stronger in the abyss.',
      'Better treasure luck.',
      'Resists monster strikes.',
    ];
    return OceanPanel(
      child: ListView.separated(
        itemCount: 4,
        separatorBuilder: (context, index) => const Divider(color: Colors.white24, height: 12),
        itemBuilder: (context, i) {
          final id = BuoyId.values[i];
          final lv = g.buoyLevel[id] ?? 0;
          return Row(
            children: [
              Sprite(Assets.buoys[i], width: 54, height: 64),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(names[i], style: Ocean.body.copyWith(fontSize: 14)),
                    Text(desc[i], style: Ocean.body.copyWith(fontSize: 11, color: Colors.white60)),
                    if (lv > 0) StarRow(lv, size: 14),
                  ],
                ),
              ),
              OceanButton(
                label: lv == 0 ? '${buoyUnlockCost[i]}g' : (lv >= 3 ? 'MAX' : 'UP ${280 * lv}g'),
                height: 36,
                fontSize: 12,
                width: 92,
                onTap: lv >= 3
                    ? null
                    : () {
                        final ok = lv == 0 ? g.unlockBuoy(id) : g.upgradeBuoy(id);
                        if (!ok) showGoldAlert(context);
                      },
              ),
            ],
          );
        },
      ),
    );
  }
}

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    final fish = catalog.where((c) => c.kind == ItemKind.fish || c.kind == ItemKind.rareFish).toList();
    final loot = catalog.where((c) => c.kind != ItemKind.fish && c.kind != ItemKind.rareFish).toList();
    return _UpgradeScaffold(
      title: 'COLLECTIONS',
      child: Row(
        children: [
          Expanded(child: _grid('Fish  ${fish.where((c) => (g.collected[c.id] ?? 0) > 0).length}/${fish.length}', fish, g)),
          const SizedBox(width: 10),
          Expanded(child: _grid('Treasures  ${loot.where((c) => (g.collected[c.id] ?? 0) > 0).length}/${loot.length}', loot, g)),
        ],
      ),
    );
  }

  Widget _grid(String title, List<CatalogItem> items, GameController g) {
    return OceanPanel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: Ocean.body.copyWith(color: Ocean.gold)),
          const SizedBox(height: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(2, 2, 2, 6),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 0.74,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  final n = g.collected[c.id] ?? 0;
                  return Opacity(
                    opacity: n > 0 ? 1 : 0.3,
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Sprite(c.sprite, fit: BoxFit.contain),
                          ),
                        ),
                        Text(
                          n > 0 ? 'x$n' : '?',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: Ocean.body.copyWith(fontSize: 10, height: 1.1),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _UpgradeScaffold(
      title: 'TASKS',
      child: Row(
        children: [
          Expanded(child: _list('Daily', dailyQuests)),
          const SizedBox(width: 10),
          Expanded(child: _list('Main', mainQuests)),
        ],
      ),
    );
  }

  Widget _list(String title, List<QuestDef> quests) {
    return OceanPanel(
      child: Column(
        children: [
          Text(title, style: Ocean.body.copyWith(color: Ocean.gold, fontSize: 18)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: quests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final q = quests[i];
                final g = context.watch<GameController>();
                final p = g.progressOf(q);
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(q.title, style: Ocean.body.copyWith(fontSize: 13)),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: (p / q.target).clamp(0, 1),
                                minHeight: 7,
                                color: Ocean.gold,
                                backgroundColor: Colors.white12,
                              ),
                            ),
                            Text('$p/${q.target}', style: Ocean.body.copyWith(fontSize: 11, color: Colors.white60)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OceanButton(
                        label: g.questClaimed.contains(q.id) ? 'DONE' : '+${q.gold}g',
                        height: 36,
                        fontSize: 12,
                        width: 84,
                        onTap: g.canClaim(q)
                            ? () {
                                g.claim(q);
                                AudioHub.I.play(Sfx.reward);
                              }
                            : null,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UpgradeScaffold extends StatelessWidget {
  const _UpgradeScaffold({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgHarbor),
          const Vignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      Expanded(child: TitleBanner(title)),
                      const SizedBox(width: 44),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const HudBar(),
                  const SizedBox(height: 8),
                  Expanded(child: ClipRect(child: child)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


