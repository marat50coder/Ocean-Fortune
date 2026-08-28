import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../link/tide_sensor.dart';
import 'chrome_veil.dart';
import 'tide_pills.dart';

class DryDock extends StatefulWidget {
  const DryDock({super.key, required this.onRetryBuild});

  final WidgetBuilder onRetryBuild;

  @override
  State<DryDock> createState() => _DryDockState();
}

class _DryDockState extends State<DryDock> with WidgetsBindingObserver {
  final TideSensor _sensor = TideSensor();
  StreamSubscription<List<ConnectivityResult>>? _linkSub;
  Timer? _probeTick;
  bool _busy = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    hideSystemChrome();

    _linkSub = _sensor.linkStream.listen((List<ConnectivityResult> now) {
      final bool live = now.any(
        (ConnectivityResult r) => r != ConnectivityResult.none,
      );
      if (live) unawaited(_probe());
    });
    _probeTick = Timer.periodic(const Duration(seconds: 4), (_) {
      unawaited(_probe());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _linkSub?.cancel();
    _probeTick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      hideSystemChrome();
      unawaited(_probe());
    }
  }

  Future<void> _probe() async {
    if (_left || !mounted) return;
    try {
      if (!await _sensor.hasLink()) return;
      if (!await _sensor.canReachOpenWater()) return;
    } catch (_) {
      return;
    }
    _leave();
  }

  Future<void> _retry() async {
    if (_busy || _left) return;
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 480));
    _leave();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder:
            (BuildContext context, Animation<double> a, Animation<double> b) =>
                widget.onRetryBuild(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final bool wide =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final double btnW = wide
        ? size.width * 0.35
        : (size.width * 0.72).clamp(220.0, 380.0);

    return Scaffold(
      backgroundColor: const Color(0xFF1A0628),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF4B1D8F),
              Color(0xFF7A2BC4),
              Color(0xFF3A0F6A),
              Color(0xFF160428),
            ],
            stops: <double>[0.0, 0.32, 0.68, 1.0],
          ),
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.wifi_off_rounded,
                        size: wide ? 72 : 88,
                        color: const Color(0xFFF6E7C1),
                      ),
                      SizedBox(height: wide ? 16 : 22),
                      const Text(
                        'NO INTERNET CONNECTION\nCheck your connection and try again',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFF6E7C1),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, wide ? 28 : 32),
              child: Center(
                child: _busy
                    ? const SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.8,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFF2C15A),
                          ),
                        ),
                      )
                    : AmberPill(
                        label: 'Retry',
                        width: btnW,
                        height: 54,
                        onPressed: _retry,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
