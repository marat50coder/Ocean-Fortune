import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../harbor/deck/chrome_veil.dart';
import '../harbor/deck/dry_dock.dart';
import '../harbor/deck/flare_invite.dart';
import '../harbor/deck/gate_art.dart';
import '../harbor/deck/tide_portal.dart';
import '../harbor/harbor_pilot.dart';
import '../harbor/link/flare_lane.dart';
import '../harbor/link/tide_sensor.dart';
import '../harbor/link/vault_chest.dart';
import '../harbor/outcome/berth.dart';
import '../screens/menu_settings.dart';
import '../state/game_controller.dart';

class LaunchCanvas extends StatefulWidget {
  const LaunchCanvas({
    super.key,
    required this.pilot,
    required this.chest,
    required this.flares,
  });

  final HarborPilot pilot;
  final VaultChest chest;
  final FlareLane flares;

  @override
  State<LaunchCanvas> createState() => _LaunchCanvasState();
}

class _LaunchCanvasState extends State<LaunchCanvas>
    with SingleTickerProviderStateMixin {
  static const Duration _pulseSpan = Duration(milliseconds: 980);

  double _fill = 0.06;
  bool _done = false;
  bool? _offline;
  String? _restoreUrl;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: _pulseSpan)..repeat();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    hideSystemChrome();
    _gate();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _gate() async {
    final bool up = await TideSensor().hasLink();
    if (!mounted) return;
    if (!up) {
      _restoreUrl =
          widget.chest.peekSheet() ?? await widget.chest.cachedHarbor();
      if (!mounted) return;
      setState(() => _offline = true);
      return;
    }
    setState(() => _offline = false);
    await _sail();
  }

  Future<void> _sail() async {
    final Berth berth = await widget.pilot.chartCourse(onProgress: _raise);
    if (!mounted || _done) return;
    _done = true;
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;

    final Widget next = switch (berth) {
      CatchBerth() => await _openCatch(),
      TideBerth(url: final String url) => _openTide(url: url),
      DryBerth() => await _openDry(),
    };
    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
  }

  Future<Widget> _openCatch() async {
    final GameController game = context.read<GameController>();
    await game.load();
    _raise(0.82);
    for (final String path in Assets.bootImages) {
      if (!mounted) break;
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {}
    }
    _raise(0.93);
    for (final String path in Assets.gameplayImages.take(18)) {
      if (!mounted) break;
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {}
    }
    _raise(1);
    return const MenuScreen();
  }

  Widget _openTide({required String url}) {
    if (widget.chest.shouldShowInvite) {
      return FlareInvite(
        chest: widget.chest,
        flares: widget.flares,
        destinationUrl: url,
      );
    }
    return TidePortal(url: url, chest: widget.chest, flares: widget.flares);
  }

  Future<Widget> _openDry() async {
    final String? cached =
        widget.chest.peekSheet() ?? await widget.chest.cachedHarbor();
    return DryDock(onRetryBuild: (_) => _restoreFrom(cached));
  }

  Widget _restoreFrom(String? url) {
    if (url != null && url.isNotEmpty) {
      return TidePortal(url: url, chest: widget.chest, flares: widget.flares);
    }
    return LaunchCanvas(
      pilot: widget.pilot,
      chest: widget.chest,
      flares: widget.flares,
    );
  }

  void _raise(double value) {
    if (mounted) setState(() => _fill = value);
  }

  @override
  Widget build(BuildContext context) {
    if (_offline != false) {
      if (_offline == true) {
        return DryDock(onRetryBuild: (_) => _restoreFrom(_restoreUrl));
      }
      return const Scaffold(backgroundColor: Color(0xFF183F8C));
    }

    final bool wide =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final String art = wide ? GateArt.loadingWide : GateArt.loadingTall;

    return Scaffold(
      backgroundColor: const Color(0xFF07101C),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(art, fit: BoxFit.cover),
          Padding(
            padding: EdgeInsets.fromLTRB(
              wide ? 64 : 32,
              16,
              wide ? 64 : 32,
              wide ? 28 : 40,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (BuildContext context, _) {
                    final int n = (_pulse.value * 4).floor() % 4;
                    return Text(
                      'Loading${'.' * n}',
                      style: const TextStyle(
                        color: Color(0xFFF6E7C1),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        letterSpacing: 0.6,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _GoldRail(value: _fill),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldRail extends StatelessWidget {
  const _GoldRail({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        return Container(
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0x66000000),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xCCF2C15A), width: 1.5),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 210),
              curve: Curves.easeOut,
              width: c.maxWidth * value.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[Color(0xFFF6D98A), Color(0xFFC47A1E)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        );
      },
    );
  }
}
