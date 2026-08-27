import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/nav.dart';
import '../state/game_controller.dart';
import '../widgets/ui.dart';
import 'menu_settings.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with SingleTickerProviderStateMixin {
  double _shown = 0.02;
  double _cap = 0.88;
  bool _ready = false;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final g = context.read<GameController>();
    _creep();
    await g.load();
    if (!mounted) return;
    setState(() => _cap = 0.62);
    for (final a in Assets.bootImages) {
      await precacheImage(AssetImage(a), context);
      if (!mounted) return;
    }
    setState(() => _cap = 0.86);
    for (final a in Assets.gameplayImages.take(18)) {
      await precacheImage(AssetImage(a), context);
      if (!mounted) return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    _ready = true;
    setState(() {
      _cap = 1;
      _shown = 1;
    });
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(FadeRoute(const MenuScreen()));
  }

  Future<void> _creep() async {
    while (mounted && !_ready) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (!mounted || _ready) return;
      setState(() {
        if (_shown < _cap) {
          _shown = (_shown + 0.012).clamp(0, _cap);
        }
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Sprite(portrait ? Assets.loadingV : Assets.loadingH, fit: BoxFit.cover),
          const Vignette(dark: 0.12),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(portrait ? 28 : 72, 16, portrait ? 28 : 72, portrait ? 36 : 22),
              child: Column(
                children: [
                  const Spacer(),
                  FadeTransition(
                    opacity: Tween(begin: 0.7, end: 1.0).animate(_pulse),
                    child: const LoadingDots(),
                  ),
                  const SizedBox(height: 14),
                  OceanProgressBar(value: _shown),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
