import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/audio.dart';
import '../core/nav.dart';
import '../core/theme.dart';
import '../state/game_controller.dart';
import '../widgets/ui.dart';
import 'gate_screens.dart';
import 'map_region.dart';
import 'port_screens.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgHarbor),
          const Vignette(dark: 0.18),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Column(
                children: [
                  const HudBar(),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Sprite(Assets.fisherman, height: MediaQuery.sizeOf(context).height * 0.78),
                        ),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              Expanded(flex: 5, child: Sprite(Assets.logo)),
                              OceanButton(
                                label: 'PLAY',
                                width: 240,
                                height: 50,
                                fontSize: 20,
                                onTap: () {
                                  AudioHub.I.open();
                                  Navigator.push(context, FadeRoute(const MapScreen()));
                                },
                              ),
                              const SizedBox(height: 10),
                              OceanButton(
                                label: 'SETTINGS',
                                width: 240,
                                height: 50,
                                fontSize: 20,
                                color: Ocean.navy,
                                dark: Ocean.deep,
                                onTap: () => Navigator.push(context, FadeRoute(const SettingsScreen())),
                              ),
                              const SizedBox(height: 10),
                              OceanButton(
                                label: 'COLLECTIONS',
                                width: 240,
                                height: 50,
                                fontSize: 20,
                                color: const Color(0xFF2A6FA8),
                                dark: const Color(0xFF163E66),
                                onTap: () => Navigator.push(context, FadeRoute(const CollectionsScreen())),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _Link('Privacy Policy', () {
                                    Navigator.push(
                                      context,
                                      FadeRoute(const WebPageScreen(title: 'Privacy Policy', url: Urls.privacy)),
                                    );
                                  }),
                                  Text('  •  ', style: Ocean.body.copyWith(color: Colors.white70)),
                                  _Link('Support', () {
                                    Navigator.push(
                                      context,
                                      FadeRoute(const WebPageScreen(title: 'Support', url: Urls.support)),
                                    );
                                  }),
                                ],
                              ),
                              const SizedBox(height: 6),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Sprite(Assets.boatMain, height: MediaQuery.sizeOf(context).height * 0.55),
                        ),
                      ],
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

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AudioHub.I.click();
        onTap();
      },
      child: Text(
        label,
        style: Ocean.body.copyWith(
          fontSize: 13,
          color: Ocean.cyan,
          decoration: TextDecoration.underline,
          decorationColor: Ocean.cyan,
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double music;
  late double sfx;
  late bool vib;

  @override
  void initState() {
    super.initState();
    music = AudioHub.I.music ? 1 : 0;
    sfx = AudioHub.I.sfx ? 1 : 0;
    vib = AudioHub.I.vibrate;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CoverBg(Assets.bgDeep),
          const Vignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      const Expanded(child: TitleBanner('SETTINGS')),
                      const SizedBox(width: 44),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        return Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 520,
                              maxHeight: box.maxHeight,
                            ),
                            child: OceanPanel(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _slider('Music', music, (v) {
                                      setState(() => music = v);
                                      context.read<GameController>().applySettings(music: v > 0.5);
                                    }),
                                    _slider('Sounds', sfx, (v) {
                                      setState(() => sfx = v);
                                      context.read<GameController>().applySettings(sfx: v > 0.5);
                                    }),
                                    SwitchListTile(
                                      dense: true,
                                      visualDensity: VisualDensity.compact,
                                      contentPadding: EdgeInsets.zero,
                                      title: Text('Vibration', style: Ocean.body.copyWith(fontSize: 16)),
                                      value: vib,
                                      activeThumbColor: Ocean.gold,
                                      onChanged: (v) {
                                        setState(() => vib = v);
                                        context.read<GameController>().applySettings(vibrate: v);
                                      },
                                    ),
                                    const Divider(color: Colors.white24, height: 12),
                                    ListTile(
                                      dense: true,
                                      visualDensity: VisualDensity.compact,
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(Icons.language, color: Ocean.gold),
                                      title: Text('Language', style: Ocean.body.copyWith(fontSize: 16)),
                                      trailing: Text('English', style: Ocean.body.copyWith(color: Ocean.cyan, fontSize: 15)),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OceanButton(
                                            label: 'PRIVACY',
                                            height: 40,
                                            fontSize: 15,
                                            color: Ocean.navy,
                                            dark: Ocean.deep,
                                            onTap: () => Navigator.push(
                                              context,
                                              FadeRoute(const WebPageScreen(title: 'Privacy Policy', url: Urls.privacy)),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: OceanButton(
                                            label: 'SUPPORT',
                                            height: 40,
                                            fontSize: 15,
                                            color: Ocean.navy,
                                            dark: Ocean.deep,
                                            onTap: () => Navigator.push(
                                              context,
                                              FadeRoute(const WebPageScreen(title: 'Support', url: Urls.support)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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

  Widget _slider(String label, double v, ValueChanged<double> on) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label, style: Ocean.body.copyWith(fontSize: 16))),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: v,
              onChanged: on,
              activeColor: Ocean.gold,
              inactiveColor: Colors.white24,
            ),
          ),
        ),
        Text(v > 0.5 ? 'On' : 'Off', style: Ocean.body.copyWith(color: Ocean.cyan, fontSize: 15)),
      ],
    );
  }
}
