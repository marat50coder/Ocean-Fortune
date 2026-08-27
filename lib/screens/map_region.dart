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
import 'port_screens.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF1A140C)),
          const CoverBg(Assets.bgCoastal),
          const Vignette(dark: 0.25),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(80, 48, 80, 20),
              child: Sprite(Assets.oceanMap, fit: BoxFit.contain),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      const Expanded(child: TitleBanner('OCEAN MAP')),
                      OceanButton(
                        label: 'PORT',
                        height: 40,
                        fontSize: 16,
                        color: const Color(0xFF2A6FA8),
                        dark: const Color(0xFF163E66),
                        onTap: () => Navigator.push(context, FadeRoute(const PortScreen())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const HudBar(),
                  const Spacer(),
                  SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: regions.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final r = regions[i];
                        final open = g.regionOpen(r.id);
                        return _RegionChip(
                          region: r,
                          open: open,
                          onTap: () => Navigator.push(context, FadeRoute(RegionScreen(region: r))),
                        );
                      },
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

class _RegionChip extends StatelessWidget {
  const _RegionChip({required this.region, required this.open, required this.onTap});
  final RegionDef region;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    return GestureDetector(
      onTap: () {
        AudioHub.I.click();
        onTap();
      },
      child: OceanPanel(
        width: 210,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Sprite(region.background, width: 64, height: 88, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(region.name, style: Ocean.body.copyWith(fontSize: 13, height: 1.1)),
                  const SizedBox(height: 6),
                  if (open)
                    Row(
                      children: List.generate(
                        region.danger,
                        (_) => const Icon(Icons.star, color: Ocean.gold, size: 12),
                      ),
                    )
                  else
                    Row(
                      children: [
                        const Icon(Icons.lock, color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${g.catchGoldTotal}/${region.unlockGold}g',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Ocean.body.copyWith(fontSize: 11, color: Ocean.gold),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RegionScreen extends StatelessWidget {
  const RegionScreen({super.key, required this.region});
  final RegionDef region;

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    final open = g.regionOpen(region.id);
    final best = g.bestRegionGold[region.id.name] ?? 0;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CoverBg(region.background),
          if (region.fog)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18)),
                ),
              ),
            ),
          const Vignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      Expanded(child: TitleBanner(region.name.toUpperCase())),
                      const SizedBox(width: 44),
                    ],
                  ),
                  const Spacer(),
                  OceanPanel(
                    width: 520,
                    child: Column(
                      children: [
                        Text(region.subtitle, textAlign: TextAlign.center, style: Ocean.body.copyWith(fontSize: 15, color: Colors.white70)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _stat(Icons.star, 'Danger', '${region.danger}/5'),
                            _stat(Icons.phishing, 'Best haul', best == 0 ? '—' : '${best}g'),
                            _stat(Icons.sailing, 'Boat', 'Lv ${region.unlockBoat}+'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (open)
                          OceanButton(
                            label: 'SAIL OUT',
                            width: 220,
                            height: 50,
                            onTap: () {
                              Navigator.pushReplacement(context, FadeRoute(GameplayScreen(region: region)));
                            },
                          )
                        else ...[
                          Text(
                            'Catch ${region.unlockGold}g total to unlock',
                            textAlign: TextAlign.center,
                            style: Ocean.body.copyWith(fontSize: 13, color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${g.catchGoldTotal} / ${region.unlockGold}g',
                            style: Ocean.body.copyWith(fontSize: 18, color: Ocean.gold),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (g.catchGoldTotal / region.unlockGold).clamp(0, 1),
                              minHeight: 8,
                              color: Ocean.gold,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          const SizedBox(height: 14),
                          OceanButton(
                            label: 'LOCKED',
                            width: 220,
                            color: Ocean.navy,
                            dark: Ocean.deep,
                            onTap: null,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData i, String k, String v) {
    return Column(
      children: [
        Icon(i, color: Ocean.gold),
        Text(k, style: Ocean.body.copyWith(fontSize: 11, color: Colors.white60)),
        Text(v, style: Ocean.body.copyWith(fontSize: 16, color: Ocean.cyan)),
      ],
    );
  }
}
