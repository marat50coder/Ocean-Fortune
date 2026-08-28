import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../constants/harbor_anchors.dart';

const Set<ConnectivityResult> _liveLinks = <ConnectivityResult>{
  ConnectivityResult.wifi,
  ConnectivityResult.mobile,
  ConnectivityResult.ethernet,
  ConnectivityResult.vpn,
  ConnectivityResult.bluetooth,
  ConnectivityResult.other,
};

class TideSensor {
  TideSensor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  int _nextHost = 0;

  Future<bool> hasLink() async {
    try {
      final List<ConnectivityResult> states = await _connectivity
          .checkConnectivity();
      return states.any(_liveLinks.contains);
    } catch (_) {
      return false;
    }
  }

  Future<bool> canReachOpenWater() async {
    if (!await hasLink()) return false;
    final Duration cap = Duration(seconds: HarborAnchors.reachSeconds);
    final List<String> hosts = HarborAnchors.reachHosts;
    for (var step = 0; step < hosts.length; step++) {
      final String host = hosts[(_nextHost + step) % hosts.length];
      try {
        final List<InternetAddress> found = await InternetAddress.lookup(
          host,
        ).timeout(cap);
        if (found.any((InternetAddress a) => a.rawAddress.isNotEmpty)) {
          _nextHost = (_nextHost + 1) % hosts.length;
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  Stream<List<ConnectivityResult>> get linkStream =>
      _connectivity.onConnectivityChanged;
}
