import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/audio.dart';
import '../core/nav.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/game_controller.dart';
import '../widgets/ui.dart';
import 'gameplay_screen.dart';
import 'map_region.dart';
import 'port_screens.dart';

class CatchResultScreen extends StatelessWidget {
  const CatchResultScreen({
    super.key,
    required this.region,
    required this.haul,
    required this.hpLeft,
    required this.maxHp,
    required this.zoneArea,
  });

  final RegionDef region;
  final List<CaughtStack> haul;
  final int hpLeft;
  final int maxHp;
  final double zoneArea;

  int get gold => haul.fold(0, (a, b) => a + b.value);

  int stars() {
    var s = 1;
    if (gold >= 80) s = 2;
    if (gold >= 180 && hpLeft == maxHp) s = 3;
    if (haul.any((e) => e.item.kind == ItemKind.artifact)) s = 3;
    if (zoneArea > 0 && zoneArea < 70000) s = (s + 1).clamp(1, 3);
    return s.clamp(1, 3);
  }

  @override
  Widget build(BuildContext context) {
    final st = stars();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CoverBg(region.background),
          const Vignette(dark: 0.4),
          SafeArea(
            child: ResultSheet(
              width: 560,
              header: const [
                TitleBanner('CATCH!'),
                SizedBox(height: 6),
              ],
              extraHeader: StarRow(st, size: 28),
              haul: haul,
              footer: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('+${gold}g', style: Ocean.title.copyWith(fontSize: 24, color: Ocean.gold)),
                  const SizedBox(height: 8),
                  OceanButton(
                    label: 'NEXT',
                    width: 200,
                    onTap: () {
                      context.read<GameController>().recordHaul(haul, region.id, st);
                      AudioHub.I.play(Sfx.reward);
                      Navigator.pushReplacement(
                        context,
                        FadeRoute(VictoryScreen(region: region, gold: gold, stars: st, haul: haul)),
                      );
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
}

class ResultSheet extends StatelessWidget {
  const ResultSheet({
    super.key,
    required this.header,
    required this.haul,
    required this.footer,
    this.extraHeader,
    this.width = 560,
  });

  final List<Widget> header;
  final Widget? extraHeader;
  final List<CaughtStack> haul;
  final Widget footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width,
              maxHeight: box.maxHeight,
            ),
            child: OceanPanel(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                children: [
                  ...header,
                  ?extraHeader,
                  const SizedBox(height: 8),
                  Expanded(child: HaulGrid(haul: haul)),
                  const SizedBox(height: 8),
                  footer,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class HaulGrid extends StatelessWidget {
  const HaulGrid({super.key, required this.haul});
  final List<CaughtStack> haul;

  @override
  Widget build(BuildContext context) {
    if (haul.isEmpty) {
      return Center(child: Text('No catch this trip', style: Ocean.body.copyWith(color: Colors.white70)));
    }
    final cols = haul.length < 4 ? haul.length : 4;
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 0.82,
      ),
      itemCount: haul.length,
      itemBuilder: (context, i) {
        final s = haul[i];
        return Column(
          children: [
            Expanded(child: Sprite(s.item.sprite, fit: BoxFit.contain)),
            Text(
              s.item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Ocean.body.copyWith(fontSize: 10, height: 1.1),
            ),
            Text('x${s.count}', style: Ocean.body.copyWith(fontSize: 12, color: Ocean.gold, height: 1.1)),
          ],
        );
      },
    );
  }
}

class VictoryScreen extends StatelessWidget {
  const VictoryScreen({
    super.key,
    required this.region,
    required this.gold,
    required this.stars,
    required this.haul,
  });
  final RegionDef region;
  final int gold;
  final int stars;
  final List<CaughtStack> haul;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CoverBg(region.background),
          const Vignette(dark: 0.45),
          SafeArea(
            child: ResultSheet(
              width: 520,
              header: const [
                TitleBanner('EXPEDITION SUCCESSFUL!'),
                SizedBox(height: 6),
              ],
              extraHeader: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StarRow(stars),
                  const SizedBox(height: 4),
                  Text('Hauled ${haul.fold<int>(0, (a, b) => a + b.count)} prizes', style: Ocean.body),
                  Text('+$gold gold', style: Ocean.body.copyWith(color: Ocean.gold, fontSize: 18)),
                ],
              ),
              haul: haul,
              footer: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OceanButton(
                    label: 'PORT',
                    width: 150,
                    color: const Color(0xFF2A6FA8),
                    dark: const Color(0xFF163E66),
                    onTap: () => Navigator.pushAndRemoveUntil(
                      context,
                      FadeRoute(const PortScreen()),
                      (r) => r.isFirst,
                    ),
                  ),
                  const SizedBox(width: 12),
                  OceanButton(
                    label: 'NEXT',
                    width: 170,
                    onTap: () => Navigator.pushAndRemoveUntil(
                      context,
                      FadeRoute(const MapScreen()),
                      (r) => r.isFirst,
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
}

class DefeatScreen extends StatelessWidget {
  const DefeatScreen({super.key, required this.region});
  final RegionDef region;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CoverBg(region.background),
          const Vignette(dark: 0.5),
          SafeArea(
            child: Center(
              child: SafePanel(
                width: 480,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TitleBanner('EXPEDITION FAILED', color: Ocean.red),
                    const SizedBox(height: 8),
                    Text('The boat took critical damage.\nProgress is saved — try again.', textAlign: TextAlign.center, style: Ocean.body.copyWith(height: 1.3)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OceanButton(
                          label: 'TO PORT',
                          width: 140,
                          color: Ocean.navy,
                          dark: Ocean.deep,
                          onTap: () => Navigator.pushAndRemoveUntil(
                            context,
                            FadeRoute(const PortScreen()),
                            (r) => r.isFirst,
                          ),
                        ),
                        const SizedBox(width: 12),
                        OceanButton(
                          label: 'RETRY',
                          width: 140,
                          onTap: () => Navigator.pushReplacement(context, FadeRoute(GameplayScreen(region: region))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MonsterScreen extends StatelessWidget {
  const MonsterScreen({super.key, required this.monster});
  final MonsterDef monster;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgDeep),
          const Vignette(dark: 0.45),
          SafeArea(
            child: Center(
              child: SafePanel(
                width: 560,
                child: Row(
                  children: [
                    Sprite(monster.sprite, width: 200, height: 200),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TitleBanner(monster.name.toUpperCase(), color: Ocean.red),
                          const SizedBox(height: 6),
                          Text(
                            'A beast is tearing at your zone! Rebuild the triangle or hold the line.',
                            textAlign: TextAlign.center,
                            style: Ocean.body.copyWith(fontSize: 14, height: 1.3),
                          ),
                          const SizedBox(height: 14),
                          OceanButton(
                            label: 'REBUILD ZONE',
                            width: 220,
                            color: Ocean.gold,
                            dark: Ocean.goldDark,
                            onTap: () => Navigator.pop(context, 'rebuild'),
                          ),
                          const SizedBox(height: 8),
                          OceanButton(
                            label: 'CONTINUE',
                            width: 220,
                            onTap: () => Navigator.pop(context, 'continue'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChestScreen extends StatelessWidget {
  const ChestScreen({super.key, required this.item, required this.canLift});
  final CatalogItem item;
  final bool canLift;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgDeep),
          const Vignette(),
          SafeArea(
            child: Center(
              child: SafePanel(
                width: 520,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TitleBanner('TREASURE CHEST'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Sprite(item.sprite, width: 140, height: 120),
                        const SizedBox(width: 16),
                        Sprite(Assets.lift, width: 140, height: 120),
                      ],
                    ),
                    Text(item.name, style: Ocean.body.copyWith(fontSize: 18, color: Ocean.gold)),
                    const SizedBox(height: 8),
                    Text(
                      canLift ? 'The winch can raise this chest.' : 'Too heavy. Upgrade the lift in Port.',
                      textAlign: TextAlign.center,
                      style: Ocean.body.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    OceanButton(
                      label: canLift ? 'LIFT' : 'LEAVE IT',
                      width: 180,
                      color: canLift ? Ocean.green : Ocean.navy,
                      dark: canLift ? Ocean.greenDark : Ocean.deep,
                      onTap: () => Navigator.pop(context, canLift),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
