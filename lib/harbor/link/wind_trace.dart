import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:appsflyer_sdk/appsflyer_sdk.dart';

import '../constants/harbor_anchors.dart';
import '../constants/sealed_cargo.dart';
import 'tide_courier.dart';

class WindTrace {
  WindTrace();

  AppsFlyerSdk? _sdk;
  Map<String, dynamic>? _install;
  Map<String, dynamic>? _wake;
  final Completer<Map<String, dynamic>> _installGate =
      Completer<Map<String, dynamic>>();
  final Completer<void> _wakeGate = Completer<void>();
  bool _lit = false;

  Future<void> light() async {
    if (_lit) return;
    _lit = true;

    final String key = HarborAnchors.windKey;
    if (key.isEmpty) {
      _finishInstall(<String, dynamic>{});
      _finishWake();
      return;
    }

    final AppsFlyerSdk sdk = AppsFlyerSdk.instance;
    _sdk = sdk;

    try {
      await sdk.registerDeepLinkListener(
        onDeepLinking: (DeepLinkResult result) {
          final Map<String, dynamic>? click = result.deepLink?.clickEvent;
          if (click != null) {
            _wake = Map<String, dynamic>.from(click);
          }
          _finishWake();
        },
      );

      await sdk.init(
        devKey: key,
        appId: HarborAnchors.storeNumericId.isEmpty
            ? null
            : HarborAnchors.storeNumericId,
      );

      await sdk.registerConversionListener(
        onConversionDataSuccess: (Map<String, dynamic> payload) {
          unawaited(_takeInstall(payload));
        },
        onConversionDataFail: (_) {
          _finishInstall(<String, dynamic>{});
        },
      );

      await sdk.registerSessionReadyListener(() {
        unawaited(_kickSession(sdk));
      });
      // v7 can fire session-ready during init, before the listener is on.
      // Without this, start() never runs and the loading screen waits the
      // full maiden timeout (~33s) for conversion data that never arrives.
      if (await sdk.isSessionReady()) {
        unawaited(_kickSession(sdk));
      }
    } catch (_) {
      _finishInstall(<String, dynamic>{});
      _finishWake();
    }
  }

  Future<void> waitSignals({int? installSeconds}) async {
    final int seconds = installSeconds ?? HarborAnchors.maidenSignalSeconds;
    await Future.wait<void>(<Future<void>>[
      _installGate.future.timeout(
        Duration(seconds: seconds),
        onTimeout: () => <String, dynamic>{},
      ),
      _wakeGate.future.timeout(
        Duration(seconds: HarborAnchors.wakeWaitSeconds),
        onTimeout: () {},
      ),
    ]);
  }

  bool _sessionSent = false;

  Future<void> _kickSession(AppsFlyerSdk sdk) async {
    if (_sessionSent) return;
    _sessionSent = true;
    try {
      await sdk.collectDataFromLauncherActivity();
    } catch (_) {}
    try {
      await sdk.start();
    } catch (_) {
      _sessionSent = false;
    }
  }

  Future<void> _takeInstall(Map<String, dynamic> payload) async {
    final String? status = payload[openPackAfStatus()]?.toString();
    if (status == openPackOrganic()) {
      final Map<String, dynamic>? rescued = await _rescueGcd().timeout(
        Duration(seconds: HarborAnchors.windRescueSeconds),
        onTimeout: () => null,
      );
      _install = rescued ?? payload;
    } else {
      _install = payload;
    }
    _finishInstall(_install ?? <String, dynamic>{});
  }

  Future<String?> craftId() async {
    if (_sdk == null) return null;
    try {
      return await _sdk!.getAppsFlyerUID();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> pack({
    required String locale,
    String? flareToken,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (_install != null) body.addAll(_install!);
    _wake?.forEach((String k, dynamic v) => body.putIfAbsent(k, () => v));

    final String? windId = await craftId();
    if (windId != null && windId.isNotEmpty) {
      body[openPackAf()] = windId;
    }
    body[openPackBundle()] = HarborAnchors.applicationId;
    body[openPackOs()] = Platform.isAndroid ? 'Android' : 'iOS';
    body[openPackStore()] = HarborAnchors.storeId;
    body[openPackLocale()] = locale;

    if (flareToken != null && flareToken.isNotEmpty) {
      body[openPackPush()] = flareToken;
    }
    final String project = HarborAnchors.flareProject;
    if (project.isNotEmpty) {
      body[openPackFire()] = project;
    }

    return body;
  }

  Future<Map<String, dynamic>?> _rescueGcd() async {
    try {
      final String? deviceUid = await craftId();
      if (deviceUid == null) return null;
      final String applicationRef = Platform.isIOS
          ? HarborAnchors.storeNumericId
          : HarborAnchors.applicationId;
      final String url = openGcdCall(applicationRef, deviceUid);
      if (url.isEmpty) return null;

      final dynamic response = await tideCourier
          .get(
            Uri.parse(url),
            headers: <String, String>{
              'authorization': 'Bearer ${HarborAnchors.windKey}',
            },
          )
          .timeout(const Duration(seconds: 11));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  void _finishInstall(Map<String, dynamic> data) {
    if (!_installGate.isCompleted) _installGate.complete(data);
  }

  void _finishWake() {
    if (!_wakeGate.isCompleted) _wakeGate.complete();
  }
}
