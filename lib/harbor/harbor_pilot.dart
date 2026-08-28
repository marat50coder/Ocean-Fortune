import 'dart:async';
import 'dart:io';

import 'constants/harbor_anchors.dart';
import 'link/flare_lane.dart';
import 'link/tide_sensor.dart';
import 'link/tide_verdict.dart';
import 'link/vault_chest.dart';
import 'link/wake_hint.dart';
import 'link/wind_trace.dart';
import 'outcome/berth.dart';

class HarborPilot {
  HarborPilot({
    required this.chest,
    required this.sensor,
    required this.wind,
    required this.verdict,
    required this.flares,
  });

  final VaultChest chest;
  final TideSensor sensor;
  final WindTrace wind;
  final TideVerdict verdict;
  final FlareLane flares;

  Future<Berth>? _busy;

  Future<Berth> chartCourse({void Function(double)? onProgress}) {
    return _busy ??= _chart(
      onProgress ?? (_) {},
    ).whenComplete(() => _busy = null);
  }

  Future<Berth> _chart(void Function(double) onProgress) async {
    if (!HarborAnchors.courseReady) {
      onProgress(1);
      return const CatchBerth();
    }

    flares.onTokenShift = _refreshToken;

    // Cold-tap URL is parked inside [FlareLane.light]. Taking it
    // first would consume a stale wake from a previous session.
    await flares.light();
    final Berth? wake = await _consumeWake();
    if (wake != null) {
      unawaited(_shadowSweep());
      onProgress(1);
      return wake;
    }

    onProgress(0.12);
    return switch (chest.memory) {
      TideMemory.idle => _plotMaiden(onProgress),
      TideMemory.current => _plotReturningTide(onProgress),
      TideMemory.shore => _plotReturningCatch(onProgress),
    };
  }

  Future<Berth> _plotMaiden(void Function(double) onProgress) async {
    if (!await sensor.hasLink()) {
      return const DryBerth(backToCatch: false);
    }
    onProgress(0.28);
    unawaited(flares.light());
    if (!await sensor.canReachOpenWater()) {
      return const DryBerth(backToCatch: false);
    }
    onProgress(0.47);
    await wind.light();
    await wind.waitSignals(installSeconds: HarborAnchors.maidenSignalSeconds);
    onProgress(0.69);
    await flares.light();
    final Berth? lateWake = await _consumeWake();
    if (lateWake != null) return lateWake;
    final TideReply reply = await _askTide();
    onProgress(1);
    if (reply.hasHarbor) {
      await chest.remember(TideMemory.current);
      return TideBerth(reply.url!);
    }
    await chest.remember(TideMemory.shore);
    return const CatchBerth();
  }

  Future<Berth> _plotReturningTide(void Function(double) onProgress) async {
    if (!await sensor.hasLink()) {
      return const DryBerth(backToCatch: false);
    }
    final String? pending = await chest.takeWake();
    if (pending != null && pending.isNotEmpty) {
      onProgress(1);
      return TideBerth(pending);
    }
    final String? cached = await chest.cachedHarbor();
    if (cached != null && !chest.harborStale) {
      onProgress(1);
      return TideBerth(cached);
    }

    await Future.wait<void>(<Future<void>>[flares.light(), wind.light()]);
    if (!await sensor.canReachOpenWater()) {
      if (cached != null) return TideBerth(cached);
      return const DryBerth(backToCatch: false);
    }
    onProgress(0.58);
    await wind.waitSignals(installSeconds: HarborAnchors.revisitSignalSeconds);
    final Berth? lateWake = await _consumeWake();
    if (lateWake != null) return lateWake;
    final TideReply reply = await _askTide();
    onProgress(1);
    if (reply.hasHarbor) return TideBerth(reply.url!);
    if (cached != null) return TideBerth(cached);
    return const DryBerth(backToCatch: false);
  }

  Future<Berth> _plotReturningCatch(void Function(double) onProgress) async {
    if (!await sensor.hasLink()) {
      onProgress(1);
      return const CatchBerth();
    }
    await Future.wait<void>(<Future<void>>[flares.light(), wind.light()]);
    if (!await sensor.canReachOpenWater()) {
      onProgress(1);
      return const CatchBerth();
    }
    onProgress(0.51);
    await wind.waitSignals(installSeconds: HarborAnchors.revisitSignalSeconds);
    final Berth? lateWake = await _consumeWake();
    if (lateWake != null) return lateWake;
    final TideReply reply = await _askTide();
    onProgress(1);
    if (!reply.hasHarbor) return const CatchBerth();
    await chest.remember(TideMemory.current);
    return TideBerth(reply.url!);
  }

  Future<Berth?> _consumeWake() async {
    final String? url = await WakeHint.take(chest);
    if (url == null || url.isEmpty) return null;
    await chest.remember(TideMemory.current);
    return TideBerth(url, fromWake: true);
  }

  Future<TideReply> _askTide({String? token}) async {
    final Map<String, dynamic> body = await wind.pack(
      locale: Platform.localeName.replaceAll('-', '_'),
      flareToken: token ?? flares.token,
    );
    return verdict.ask(body);
  }

  Future<void> _shadowSweep() async {
    try {
      await Future.wait<void>(<Future<void>>[flares.light(), wind.light()]);
      await wind.waitSignals(
        installSeconds: HarborAnchors.revisitSignalSeconds,
      );
      await _askTide();
    } catch (_) {}
  }

  Future<void> _refreshToken(String token) async {
    try {
      await _askTide(token: token);
    } catch (_) {}
  }
}
