import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../constants/harbor_anchors.dart';
import '../link/craft_badge.dart';
import '../link/flare_lane.dart';
import '../link/page_patches.dart';
import '../link/tide_sensor.dart';
import '../link/vault_chest.dart';
import 'chrome_veil.dart';
import 'dry_dock.dart';

class TidePortal extends StatefulWidget {
  const TidePortal({
    super.key,
    required this.url,
    required this.chest,
    required this.flares,
  });

  final String url;
  final VaultChest chest;
  final FlareLane flares;

  @override
  State<TidePortal> createState() => _TidePortalState();
}

class _TidePortalState extends State<TidePortal> with WidgetsBindingObserver {
  late final WebViewController _sheet;
  bool _veil = true;
  bool _dryShown = false;
  String? _lastFrame;
  int _loops = 0;
  Timer? _dropTimer;
  StreamSubscription<List<ConnectivityResult>>? _linkSub;

  static const MethodChannel _picker = MethodChannel('quay.berth.pick');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    hideSystemChrome();
    _mountSheet();
    unawaited(widget.chest.keepSheet(widget.url));

    widget.flares.onWarmUrl = (String url) {
      if (mounted) _sheet.loadRequest(Uri.parse(url));
    };

    _linkSub = TideSensor().linkStream.listen((List<ConnectivityResult> r) {
      final bool silent =
          r.isNotEmpty &&
          r.every((ConnectivityResult e) => e == ConnectivityResult.none);
      if (!silent) {
        _dropTimer?.cancel();
        return;
      }
      _dropTimer?.cancel();
      _dropTimer = Timer(
        Duration(milliseconds: HarborAnchors.dropSettleMs),
        _openDry,
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) hideSystemChrome();
  }

  void _mountSheet() {
    _sheet = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(CraftBadge.userAgent)
      ..setBackgroundColor(Colors.black)
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _veil = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _veil = false);
            _loops = 0;
            PagePatches.apply(_sheet);
          },
          onWebResourceError: _onFault,
          onNavigationRequest: _onNav,
        ),
      );

    _tuneAndroid();
    _sheet.loadRequest(Uri.parse(widget.url));
  }

  void _onFault(WebResourceError err) {
    if (err.isForMainFrame != true) return;

    final String blurb = err.description.toLowerCase();
    final bool looped =
        blurb.contains('too_many_redirects') ||
        blurb.contains('too many redirects') ||
        err.errorCode == -1007 ||
        err.errorCode == -9;

    if (looped && _lastFrame != null && _loops < HarborAnchors.loopRetries) {
      _loops += 1;
      _sheet.loadRequest(Uri.parse(_lastFrame!));
      return;
    }

    if (mounted) setState(() => _veil = true);

    final bool dnsOrDrop =
        blurb.contains('name_not_resolved') ||
        blurb.contains('err_name_not_resolved') ||
        blurb.contains('address_unreachable') ||
        blurb.contains('internet_disconnected') ||
        blurb.contains('network_changed') ||
        err.errorCode == -105 ||
        err.errorCode == -106 ||
        err.errorCode == -21 ||
        err.errorCode == -2 ||
        err.errorCode == -6;

    if (dnsOrDrop) {
      _openDry();
    } else {
      _probeThenDry();
    }
  }

  NavigationDecision _onNav(NavigationRequest req) {
    final Uri? uri = Uri.tryParse(req.url);
    if (uri == null) return NavigationDecision.prevent;
    const Set<String> stay = <String>{'http', 'https', 'about', 'data', 'blob'};
    if (stay.contains(uri.scheme)) {
      if (req.isMainFrame) {
        _lastFrame = req.url;
        unawaited(widget.chest.keepSheet(req.url));
      }
      return NavigationDecision.navigate;
    }
    _handOff(uri);
    return NavigationDecision.prevent;
  }

  void _tuneAndroid() {
    if (!Platform.isAndroid) return;
    if (_sheet.platform is! AndroidWebViewController) return;
    final AndroidWebViewController controller =
        _sheet.platform as AndroidWebViewController;

    controller.setMediaPlaybackRequiresUserGesture(false);
    controller.setOnPlatformPermissionRequest(
      (PlatformWebViewPermissionRequest r) => r.grant(),
    );
    controller.setOnShowFileSelector(_chooseFiles);

    final AndroidWebViewCookieManager cookies = AndroidWebViewCookieManager(
      AndroidWebViewCookieManagerCreationParams.fromPlatformWebViewCookieManagerCreationParams(
        const PlatformWebViewCookieManagerCreationParams(),
      ),
    );
    cookies.setAcceptThirdPartyCookies(controller, true);
  }

  Future<List<String>> _chooseFiles(FileSelectorParams params) async {
    try {
      final List<Object?>? picked = await _picker
          .invokeMethod<List<Object?>>('openChooser', <String, Object>{
            'allowMany': params.mode == FileSelectorMode.openMultiple,
            'types': params.acceptTypes
                .where((String t) => t.trim().isNotEmpty)
                .toList(),
          });
      if (picked == null) return const <String>[];
      return picked.whereType<String>().toList();
    } catch (_) {
      return const <String>[];
    }
  }

  Future<void> _handOff(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _probeThenDry() async {
    if (_dryShown) return;
    final bool online = await TideSensor().canReachOpenWater();
    if (online) return;
    _openDry();
  }

  void _openDry() {
    if (_dryShown || !mounted) return;
    _dryShown = true;
    final String current = _lastFrame ?? widget.url;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DryDock(
          onRetryBuild: (_) => TidePortal(
            url: current,
            chest: widget.chest,
            flares: widget.flares,
          ),
        ),
      ),
    );
  }

  Future<void> _rewind() async {
    if (await _sheet.canGoBack()) await _sheet.goBack();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dropTimer?.cancel();
    _linkSub?.cancel();
    widget.flares.onWarmUrl = null;
    hideSystemChrome();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) async {
        if (!didPop) await _rewind();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Padding(
              padding: MediaQuery.viewPaddingOf(context),
              child: WebViewWidget(controller: _sheet),
            ),
            if (_veil)
              const ColoredBox(
                color: Color(0x99000000),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFF2C15A),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
