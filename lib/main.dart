import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'harbor/deck/chrome_veil.dart';
import 'harbor/harbor_pilot.dart';
import 'harbor/link/craft_badge.dart';
import 'harbor/link/flare_lane.dart';
import 'harbor/link/tide_sensor.dart';
import 'harbor/link/tide_verdict.dart';
import 'harbor/link/vault_chest.dart';
import 'harbor/link/wind_trace.dart';
import 'launchpad/launch_canvas.dart';
import 'state/game_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  hideSystemChrome();

  FirebaseMessaging.onBackgroundMessage(harborFlareBackground);
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {}

  await CraftBadge.warm();

  final VaultChest chest = VaultChest();
  await chest.warm();

  final TideSensor sensor = TideSensor();
  final WindTrace wind = WindTrace();
  final TideVerdict verdict = TideVerdict(chest);
  final FlareLane flares = FlareLane(chest);

  final HarborPilot pilot = HarborPilot(
    chest: chest,
    sensor: sensor,
    wind: wind,
    verdict: verdict,
    flares: flares,
  );

  unawaited(flares.light());

  runApp(OceanFortuneApp(pilot: pilot, chest: chest, flares: flares));
}

class OceanFortuneApp extends StatefulWidget {
  const OceanFortuneApp({
    super.key,
    required this.pilot,
    required this.chest,
    required this.flares,
  });

  final HarborPilot pilot;
  final VaultChest chest;
  final FlareLane flares;

  @override
  State<OceanFortuneApp> createState() => _OceanFortuneAppState();
}

class _OceanFortuneAppState extends State<OceanFortuneApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    hideSystemChrome();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) hideSystemChrome();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: MaterialApp(
        title: 'Ocean Fortune',
        debugShowCheckedModeBanner: false,
        theme: Ocean.theme(),
        home: LaunchCanvas(
          pilot: widget.pilot,
          chest: widget.chest,
          flares: widget.flares,
        ),
      ),
    );
  }
}
