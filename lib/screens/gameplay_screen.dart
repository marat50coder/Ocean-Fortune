import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/audio.dart';
import '../core/geometry.dart';
import '../core/nav.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/game_controller.dart';
import '../widgets/ui.dart';
import 'menu_settings.dart';
import 'result_screens.dart';

class SeaObj {
  SeaObj({
    required this.item,
    required this.pos,
    required this.size,
    this.hidden = false,
    this.scenery = false,
    this.sprite,
    this.monster,
    Offset? vel,
    double? heading,
    this.turn = 0,
    double? cruise,
  })  : vel = vel ?? Offset.zero,
        heading = heading ??
            (vel != null && vel.distance > 0.001 ? vel.direction : Random().nextDouble() * pi * 2),
        cruise = cruise ?? vel?.distance ?? 0;

  final CatalogItem? item;
  Offset pos;
  Offset vel;
  double heading;
  double turn;
  double cruise;
  final double size;
  bool hidden;
  final bool scenery;
  final String? sprite;
  final MonsterDef? monster;
  bool taken = false;
  double phase = Random().nextDouble() * pi * 2;
  bool facingLeft = false;

  String get art => sprite ?? item!.sprite;
  bool get swims =>
      !scenery && monster == null && item != null && (item!.kind == ItemKind.fish || item!.kind == ItemKind.rareFish);
}

class DroppedBuoy {
  DroppedBuoy(this.pos, this.type);
  Offset pos;
  final BuoyId type;
}

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.region});
  final RegionDef region;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with TickerProviderStateMixin {
  final rng = Random();
  Offset boat = const Offset(0.62, 0.55);
  final List<DroppedBuoy> buoys = [];
  BuoyId selectedBuoy = BuoyId.standard;
  final List<SeaObj> world = [];
  final List<CaughtStack> hold = [];
  int hp = 3;
  int? draggingBuoy;
  bool draggingBoat = false;
  bool zoneReady = false;
  bool scanning = false;
  bool busy = false;
  String hint = 'Set 3 buoys to form a catch zone';
  late final AnimationController idle;
  Size? lastSize;
  DateTime _lastTick = DateTime.now();

  GameController get game => context.read<GameController>();
  RegionDef get region => widget.region;

  int get used => hold.fold(0, (a, b) => a + b.space);
  int get cap => game.holdCap;

  Offset _clampWorld(Offset n) => Offset(n.dx.clamp(0.04, 0.96), n.dy.clamp(0.08, 0.92));

  bool _artFacesLeft(SeaObj o) {
    const left = {
      'fish_stripe',
      'fish_puffer',
      'fish_barracuda',
      'fish_purple',
      'fish_cosmic',
      'fish_crystal',
      'fish_runic',
    };
    return o.item != null && left.contains(o.item!.id);
  }

  double _turnToward(double from, double to, double maxStep) {
    var d = (to - from + pi) % (2 * pi) - pi;
    if (d > maxStep) d = maxStep;
    if (d < -maxStep) d = -maxStep;
    return from + d;
  }

  @override
  void initState() {
    super.initState();
    hp = game.maxHp;
    if (region.id == RegionId.coastal) boat = const Offset(0.62, 0.52);
    idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    idle.addListener(_onTick);
  }

  @override
  void dispose() {
    idle.removeListener(_onTick);
    idle.dispose();
    super.dispose();
  }

  void _onTick() {
    final now = DateTime.now();
    final dt = (now.difference(_lastTick).inMilliseconds / 1000).clamp(0.0, 0.05);
    _lastTick = now;
    _swim(dt);
    if (mounted) setState(() {});
  }

  void _swim(double dt) {
    if (world.isEmpty) return;
    for (final o in world) {
      if (o.taken || (!o.swims && o.monster == null)) continue;
      o.phase += dt * 1.15;
      o.turn += (rng.nextDouble() - 0.5) * 1.6 * dt;
      o.turn *= pow(0.35, dt).toDouble();
      o.turn = o.turn.clamp(-0.45, 0.45);
      var h = o.heading + o.turn * dt;

      final nearL = o.pos.dx < 0.12;
      final nearR = o.pos.dx > 0.88;
      final nearT = o.pos.dy < 0.14;
      final nearB = o.pos.dy > 0.86;
      if (nearL || nearR || nearT || nearB) {
        final ix = nearL ? 1.0 : (nearR ? -1.0 : 0.0);
        final iy = nearT ? 1.0 : (nearB ? -1.0 : 0.0);
        h = _turnToward(h, Offset(ix, iy).direction, 1.8 * dt);
      }

      o.heading = h;
      final speed = (o.cruise <= 0 ? 0.03 : o.cruise) * (0.96 + 0.04 * sin(o.phase));
      o.vel = Offset.fromDirection(o.heading, speed);
      o.pos += o.vel * dt;
      o.facingLeft = cos(o.heading) < 0;
      o.pos = _clampWorld(o.pos);
    }
  }

  void _spawn(Size size) {
    lastSize = size;
    if (world.isNotEmpty) return;
    Offset randPos() => Offset(0.10 + rng.nextDouble() * 0.80, 0.16 + rng.nextDouble() * 0.68);

    void addScenery(List<String> arts, int n, double sz) {
      for (var i = 0; i < n; i++) {
        world.add(SeaObj(
          item: null,
          scenery: true,
          sprite: arts[rng.nextInt(arts.length)],
          pos: randPos(),
          size: sz * (0.85 + rng.nextDouble() * 0.4),
        ));
      }
    }

    addScenery(Assets.corals, region.id == RegionId.coral ? 5 : 2, 88);
    addScenery(Assets.seaweed, 3, 92);
    addScenery(Assets.rocks, 3, 90);
    addScenery(Assets.plants, 2, 78);
    if (region.id == RegionId.archipelago) {
      world.add(SeaObj(item: null, scenery: true, sprite: Assets.statue, pos: const Offset(0.18, 0.52), size: 120));
      world.add(SeaObj(item: null, scenery: true, sprite: Assets.sunkenShip, pos: Offset(0.72, 0.58), size: 160));
    }
    if (region.danger >= 3) {
      world.add(SeaObj(item: null, scenery: true, sprite: Assets.sunkenBoat, pos: Offset(0.80, 0.36), size: 110));
    }

    List<CatalogItem> poolFor() {
      final list = <CatalogItem>[];
      for (final c in catalog) {
        final d = region.danger;
        if (c.kind == ItemKind.fish && c.rarity <= 2) list.add(c);
        if (c.kind == ItemKind.rareFish && d >= c.rarity - 1) list.add(c);
        if (c.kind == ItemKind.resource && d >= c.rarity - 1) list.add(c);
        if (c.kind == ItemKind.chest && d >= c.rarity - 1) list.add(c);
        if (c.kind == ItemKind.artifact && d >= 3 && c.rarity <= d) list.add(c);
      }
      return list;
    }

    final pool = poolFor();
    final count = 12 + region.danger * 2;
    for (var i = 0; i < count; i++) {
      final weights = <CatalogItem, int>{};
      for (final c in pool) {
        var w = 8 - c.rarity * 2;
        if (c.kind == ItemKind.fish) w += 8;
        if (c.kind == ItemKind.rareFish) w += region.danger;
        if (c.kind == ItemKind.chest) w += 1;
        weights[c] = max(1, w);
      }
      final pick = _weighted(weights);
      final heading = rng.nextDouble() * pi * 2;
      final cruise = pick.kind == ItemKind.rareFish
          ? 0.038
          : (pick.kind == ItemKind.fish ? 0.030 : 0.0);
      world.add(SeaObj(
        item: pick,
        pos: randPos(),
        size: pick.kind == ItemKind.chest
            ? 70
            : (pick.kind == ItemKind.rareFish ? 64 : (pick.kind == ItemKind.fish ? 54 : 56)),
        hidden: region.fog && rng.nextDouble() < 0.45,
        heading: heading,
        cruise: cruise,
        vel: cruise == 0 ? Offset.zero : Offset.fromDirection(heading, cruise),
      ));
    }

    final mCount = region.danger >= 5 ? 2 : (rng.nextDouble() < 0.18 * region.danger ? 1 : (region.danger >= 2 ? 1 : 0));
    for (var i = 0; i < mCount; i++) {
      final m = region.id == RegionId.archipelago && i == 0
          ? const MonsterDef('giant', 'Leviathan', Assets.giant)
          : monsters[rng.nextInt(monsters.length)];
      final heading = rng.nextDouble() * pi * 2;
      world.add(SeaObj(
        item: null,
        monster: m,
        sprite: m.sprite,
        pos: randPos(),
        size: m.id == 'giant' ? 160 : 88,
        heading: heading,
        cruise: 0.024,
        vel: Offset.fromDirection(heading, 0.024),
      ));
    }
  }

  CatalogItem _weighted(Map<CatalogItem, int> w) {
    final total = w.values.fold(0, (a, b) => a + b);
    var roll = rng.nextInt(total);
    for (final e in w.entries) {
      roll -= e.value;
      if (roll < 0) return e.key;
    }
    return w.keys.first;
  }

  Offset _toPx(Offset n, Size s) => Offset(n.dx * s.width, n.dy * s.height);
  Offset _toN(Offset p, Size s) => _clampWorld(Offset(p.dx / s.width, p.dy / s.height));

  void _placeOrDrag(Offset local, Size size, {required bool down}) {
    if (busy) return;
    final near = _hitBuoy(local, size);
    if (down) {
      if (near != null) {
        draggingBuoy = near;
        draggingBoat = false;
        return;
      }
      final bpx = _toPx(boat, size);
      if ((local - bpx).distance < 48) {
        draggingBoat = true;
        draggingBuoy = null;
        return;
      }
      if (buoys.length < 3) {
        if ((game.buoyLevel[selectedBuoy] ?? 0) <= 0) {
          setState(() => hint = 'That buoy is locked — upgrade it in Port');
          return;
        }
        final n = _toN(local, size);
        buoys.add(DroppedBuoy(n, selectedBuoy));
        AudioHub.I.play(Sfx.click);
        if (buoys.length == 3) {
          zoneReady = true;
          game.noteZone();
          AudioHub.I.play(Sfx.zone);
          hint = 'Zone set — drop the net to haul!';
        } else {
          hint = 'Set ${3 - buoys.length} more buoy${buoys.length == 2 ? '' : 's'}';
        }
        setState(() {});
      }
    }
  }

  int? _hitBuoy(Offset local, Size size) {
    for (var i = 0; i < buoys.length; i++) {
      if ((local - _toPx(buoys[i].pos, size)).distance < 36) return i;
    }
    return null;
  }

  void _move(Offset local, Size size) {
    if (draggingBuoy != null) {
      buoys[draggingBuoy!].pos = _toN(local, size);
    } else if (draggingBoat) {
      boat = _toN(local, size);
    }
  }

  List<SeaObj> _inside(Size size) {
    if (buoys.length < 3) return [];
    final a = buoys[0].pos;
    final b = buoys[1].pos;
    final c = buoys[2].pos;
    return world.where((o) {
      if (o.taken || o.scenery) return false;
      if (o.hidden && !scanning) return false;
      return pointInTriangle(o.pos, a, b, c);
    }).toList();
  }

  Future<void> _net() async {
    if (!zoneReady || busy || buoys.length < 3) return;
    final size = lastSize;
    if (size == null) return;
    final caught = _inside(size);
    final monstersHit = caught.where((e) => e.monster != null).toList();
    if (monstersHit.isNotEmpty) {
      busy = true;
      AudioHub.I.play(Sfx.monster);
      game.noteMonster();
      final m = monstersHit.first.monster!;
      final act = await Navigator.push<String>(context, FadeRoute(MonsterScreen(monster: m)));
      if (!mounted) return;
      if (act == 'rebuild') {
        monstersHit.first.taken = true;
        buoys.clear();
        zoneReady = false;
        hint = 'Zone broken. Set 3 buoys again';
        AudioHub.I.play(Sfx.buoyDown);
        busy = false;
        setState(() {});
        return;
      }
      hp--;
      monstersHit.first.taken = true;
      for (final o in caught.where((e) => e.item?.kind == ItemKind.fish).take(4)) {
        o.taken = true;
      }
      if (hp <= 0) {
        AudioHub.I.play(Sfx.failed);
        if (!mounted) return;
        Navigator.pushReplacement(context, FadeRoute(DefeatScreen(region: region)));
        return;
      }
      hint = 'The beast fled. Haul what remains!';
      busy = false;
      setState(() {});
      return;
    }

    final loot = caught.where((e) => e.item != null).toList();
    if (loot.isEmpty) {
      setState(() => hint = 'They slipped out — reshape the zone');
      return;
    }

    for (final o in loot.where((e) => e.item!.kind == ItemKind.chest)) {
      final can = o.item!.liftNeed <= game.liftLevel;
      final ok = await Navigator.push<bool>(
        context,
        FadeRoute(ChestScreen(item: o.item!, canLift: can)),
      );
      if (ok != true) o.taken = true;
    }

    busy = true;
    var added = 0;
    for (final o in loot) {
      if (o.taken || o.item == null) continue;
      if (used + o.item!.space > cap) {
        hint = 'Hold full — sail home or catch a smaller haul';
        break;
      }
      o.taken = true;
      added++;
      final existing = hold.where((s) => s.item.id == o.item!.id);
      if (existing.isNotEmpty) {
        existing.first.count++;
      } else {
        hold.add(CaughtStack(o.item!, 1));
      }
      if (o.item!.kind == ItemKind.rareFish) {
        AudioHub.I.play(Sfx.rare);
      } else if (o.item!.kind == ItemKind.chest) {
        AudioHub.I.play(Sfx.chest);
      } else {
        AudioHub.I.play(Sfx.fish);
      }
      setState(() {});
      await Future<void>.delayed(const Duration(milliseconds: 90));
    }
    busy = false;
    if (added > 0) {
      hint = added == 1 ? 'Caught 1 prize' : 'Caught $added prizes';
    }
    setState(() {});
  }

  Future<void> _scan() async {
    if (scanning) return;
    setState(() {
      scanning = true;
      hint = 'Telescope scanning the depths...';
    });
    await Future<void>.delayed(const Duration(seconds: 6));
    if (mounted) {
      setState(() {
        scanning = false;
        hint = zoneReady ? 'Fish are darting out — drop the net!' : hint;
      });
    }
  }

  void _home() {
    if (hold.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final area = buoys.length == 3 && lastSize != null
        ? triangleArea(_toPx(buoys[0].pos, lastSize!), _toPx(buoys[1].pos, lastSize!), _toPx(buoys[2].pos, lastSize!))
        : 0.0;
    Navigator.pushReplacement(
      context,
      FadeRoute(CatchResultScreen(region: region, haul: hold, hpLeft: hp, maxHp: game.maxHp, zoneArea: area)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        _spawn(size);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) => _placeOrDrag(e.localPosition, size, down: true),
                onPointerMove: (e) => _move(e.localPosition, size),
                onPointerUp: (_) {
                  draggingBoat = false;
                  draggingBuoy = null;
                },
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    CoverBg(region.background),
                    if (region.fog)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: scanning ? 0.04 : 0.22),
                            ),
                          ),
                        ),
                      ),
                    if (buoys.isNotEmpty)
                      CustomPaint(
                        painter: DashedPathPainter(
                          points: [for (final b in buoys) _toPx(b.pos, size)],
                          color: const Color(0xFFB8FFF5),
                          fill: buoys.length == 3 ? const Color(0x5539E7FF) : null,
                          stroke: 3.2,
                        ),
                      ),
                    ..._props(size),
                    _boatWidget(size),
                    ..._buoyWidgets(size),
                    const Vignette(dark: 0.16),
                  ],
                ),
              ),
            ),
            Positioned.fill(child: SafeArea(child: _hud())),
          ],
        );
      }),
    );
  }

  List<Widget> _props(Size size) {
    final t = idle.value * 2 * pi;
    final list = <Widget>[];
    for (final o in world) {
      if (o.taken) continue;
      if (o.hidden && !scanning) continue;
      final px = _toPx(o.pos, size);
      final bob = sin(t + o.phase) * (o.scenery ? 1.5 : 5.0);
      final inZone = buoys.length == 3 && pointInTriangle(o.pos, buoys[0].pos, buoys[1].pos, buoys[2].pos);
      final fishy = o.swims;
      final w = fishy ? o.size * 1.15 : o.size;
      final h = fishy ? o.size : o.size * (o.item?.kind == ItemKind.chest ? 1.05 : 1.0);
      list.add(Positioned(
        left: px.dx - w / 2,
        top: px.dy - h / 2 + bob,
        width: w,
        height: h,
        child: IgnorePointer(
          child: Transform.flip(
            flipX: o.facingLeft ^ _artFacesLeft(o),
            filterQuality: FilterQuality.high,
            child: DecoratedBox(
              decoration: inZone && !o.scenery
                  ? BoxDecoration(
                      boxShadow: [BoxShadow(color: Ocean.cyan.withValues(alpha: 0.55), blurRadius: 18, spreadRadius: 1)],
                    )
                  : const BoxDecoration(),
              child: Sprite(o.art, fit: BoxFit.contain),
            ),
          ),
        ),
      ));
    }
    return list;
  }

  Widget _boatWidget(Size size) {
    final px = _toPx(boat, size);
    const w = 128.0;
    return Positioned(
      left: px.dx - w / 2,
      top: px.dy - 44,
      width: w,
      height: 88,
      child: IgnorePointer(child: Sprite(game.boatSprite())),
    );
  }

  List<Widget> _buoyWidgets(Size size) {
    final out = <Widget>[];
    for (final b in buoys) {
      final px = _toPx(b.pos, size);
      final selected = b.type == selectedBuoy;
      out.add(Positioned(
        left: px.dx - 26,
        top: px.dy - 40,
        width: 52,
        height: 68,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: selected
                ? BoxDecoration(
                    boxShadow: [
                      BoxShadow(color: Ocean.gold.withValues(alpha: 0.85), blurRadius: 16, spreadRadius: 2),
                    ],
                  )
                : const BoxDecoration(),
            child: Sprite(Assets.buoys[b.type.index]),
          ),
        ),
      ));
    }
    return out;
  }

  Widget _hud() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 6,
          left: 10,
          right: 10,
          child: HudBar(
            hold: used,
            holdMax: cap,
            trailing: Row(
              children: [
                ...List.generate(
                  game.maxHp,
                  (i) => Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Icon(Icons.favorite, size: 16, color: i < hp ? Ocean.red : Colors.white24),
                  ),
                ),
                const SizedBox(width: 6),
                RoundIconBtn(
                  icon: Icons.settings,
                  size: 40,
                  onTap: () => Navigator.push(context, FadeRoute(const SettingsScreen())),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 50,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Ocean.cyan.withValues(alpha: 0.5)),
              ),
              child: Text(hint, style: Ocean.body.copyWith(fontSize: 13)),
            ),
          ),
        ),
        Positioned(
          left: 10,
          right: 10,
          bottom: 8,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _circleAction(Icons.visibility, 'Scan', _scan, highlight: scanning),
              const SizedBox(width: 8),
              Expanded(child: _buoyTray()),
              const SizedBox(width: 8),
              _circleAction(Icons.grid_on, 'Net', _net, highlight: zoneReady),
              const SizedBox(width: 8),
              OceanButton(
                label: hold.isEmpty ? 'LEAVE' : 'SAIL HOME',
                height: 44,
                fontSize: 14,
                color: hold.isEmpty ? Ocean.navy : Ocean.gold,
                dark: hold.isEmpty ? Ocean.deep : Ocean.goldDark,
                onTap: _home,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _circleAction(IconData icon, String label, VoidCallback on, {bool highlight = false}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            AudioHub.I.click();
            on();
          },
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Ocean.navy,
              border: Border.all(color: highlight ? Ocean.cyan : Ocean.gold, width: 2.2),
              boxShadow: highlight ? [BoxShadow(color: Ocean.cyan.withValues(alpha: 0.5), blurRadius: 12)] : null,
            ),
            child: Icon(icon, color: highlight ? Ocean.cyan : Ocean.gold),
          ),
        ),
        Text(label, style: Ocean.body.copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _buoyTray() {
    return OceanPanel(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      height: 78,
      child: Row(
        children: [
          for (final id in BuoyId.values)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  AudioHub.I.click();
                  setState(() => selectedBuoy = id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: selectedBuoy == id ? const Color(0x66FFC938) : Colors.black26,
                    border: Border.all(
                      color: selectedBuoy == id ? Ocean.gold : Colors.white24,
                      width: selectedBuoy == id ? 3 : 1,
                    ),
                    boxShadow: selectedBuoy == id
                        ? [BoxShadow(color: Ocean.gold.withValues(alpha: 0.7), blurRadius: 10)]
                        : null,
                  ),
                  child: Opacity(
                    opacity: (game.buoyLevel[id] ?? 0) > 0 ? 1 : 0.4,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Sprite(Assets.buoys[id.index], height: 58),
                        if ((game.buoyLevel[id] ?? 0) <= 0)
                          const Icon(Icons.lock, color: Colors.white70, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
