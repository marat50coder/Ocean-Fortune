import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import '../constants/harbor_anchors.dart';
import '../constants/sealed_cargo.dart';

class CraftBadge {
  CraftBadge._();

  static String _badge = '';

  static String get userAgent {
    if (_badge.isEmpty) return _standIn();
    return _badge;
  }

  static Future<void> warm() async {
    try {
      final DeviceInfoPlugin plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final AndroidDeviceInfo info = await plugin.androidInfo;
        _badge = _composeAndroid(
          release: info.version.release,
          brand: _capFirst(info.brand),
          model: info.model,
          buildTag: info.display.isNotEmpty ? info.display : info.id,
        );
      } else if (Platform.isIOS) {
        final IosDeviceInfo info = await plugin.iosInfo;
        _badge = _composeIos(info.systemVersion);
      }
    } catch (_) {
      _badge = _standIn();
    }
  }

  static String _composeAndroid({
    required String release,
    required String brand,
    required String model,
    required String buildTag,
  }) {
    final String chrome = _orPacked(openChromeVer(), _units(_chromeUnits));
    final String webkit = _orPacked(openWebkitVer(), _units(_webkitUnits));
    final String head = _orPacked(openUaHead(), _units(_headUnits));
    final String linux = _orPacked(openUaLinux(), _units(_linuxUnits));
    final String build = _orPacked(openUaBuild(), _units(_buildUnits));
    final String close = _orPacked(openUaClose(), _units(_closeUnits));
    final String engine = _orPacked(openUaEngine(), _units(_engineUnits));
    final String tail = _orPacked(openUaTail(), _units(_tailUnits));
    final String chromeMark = _orPacked(
      openUaChrome(),
      _units(_chromeMarkUnits),
    );
    final String safari = _orPacked(openUaSafari(), _units(_safariUnits));

    final String base =
        '$head $linux $release; $brand $model'
        '$build$buildTag$close'
        '$engine$webkit$tail'
        '$chromeMark$chrome'
        '$safari$webkit';

    final String idMark = openIdMark();
    if (idMark.isEmpty) return base;
    return '$base $idMark${HarborAnchors.applicationId} '
        '${openNameMark()}${openDisplayMark()}';
  }

  static String _composeIos(String iosVersion) {
    final String cpu = iosVersion.replaceAll('.', '_');
    final String webkit = _orPacked(openWebkitVer(), _units(_iosWebkitUnits));
    final String head = _orPacked(openUaHead(), _units(_headUnits));
    final String engine = _orPacked(openUaEngine(), _units(_engineUnits));
    final String tail = _orPacked(openUaTail(), _units(_tailUnits));
    return '$head ${_units(_iosOpenUnits)}$cpu${_units(_iosCloseUnits)}'
        '$engine$webkit$tail'
        '${_units(_iosVerUnits)}$iosVersion${_units(_iosSafariUnits)}$webkit';
  }

  static String _standIn() => _composeAndroid(
    release: '16',
    brand: 'Google',
    model: 'Pixel 8a',
    buildTag: 'BP2A.250605.031.A2',
  );

  static String _orPacked(String packed, String fallback) =>
      packed.isNotEmpty ? packed : fallback;

  static String _capFirst(String v) {
    if (v.isEmpty) return v;
    return v[0].toUpperCase() + v.substring(1);
  }

  static String _units(List<int> codes) => String.fromCharCodes(codes);

  static const List<int> _headUnits = <int>[
    77,
    111,
    122,
    105,
    108,
    108,
    97,
    47,
    53,
    46,
    48,
  ];
  static const List<int> _linuxUnits = <int>[
    40,
    76,
    105,
    110,
    117,
    120,
    59,
    32,
    65,
    110,
    100,
    114,
    111,
    105,
    100,
  ];
  static const List<int> _buildUnits = <int>[32, 66, 117, 105, 108, 100, 47];
  static const List<int> _closeUnits = <int>[41];
  static const List<int> _engineUnits = <int>[
    32,
    65,
    112,
    112,
    108,
    101,
    87,
    101,
    98,
    75,
    105,
    116,
    47,
  ];
  static const List<int> _tailUnits = <int>[
    32,
    40,
    75,
    72,
    84,
    77,
    76,
    44,
    32,
    108,
    105,
    107,
    101,
    32,
    71,
    101,
    99,
    107,
    111,
    41,
  ];
  static const List<int> _chromeMarkUnits = <int>[
    32,
    67,
    104,
    114,
    111,
    109,
    101,
    47,
  ];
  static const List<int> _safariUnits = <int>[
    32,
    77,
    111,
    98,
    105,
    108,
    101,
    32,
    83,
    97,
    102,
    97,
    114,
    105,
    47,
  ];
  static const List<int> _chromeUnits = <int>[
    49,
    52,
    57,
    46,
    48,
    46,
    55,
    54,
    56,
    52,
    46,
    56,
    55,
  ];
  static const List<int> _webkitUnits = <int>[53, 51, 55, 46, 51, 54];
  static const List<int> _iosWebkitUnits = <int>[
    54,
    48,
    53,
    46,
    49,
    46,
    49,
    53,
  ];
  static const List<int> _iosOpenUnits = <int>[
    40,
    105,
    80,
    104,
    111,
    110,
    101,
    59,
    32,
    67,
    80,
    85,
    32,
    105,
    80,
    104,
    111,
    110,
    101,
    32,
    79,
    83,
    32,
  ];
  static const List<int> _iosCloseUnits = <int>[
    32,
    108,
    105,
    107,
    101,
    32,
    77,
    97,
    99,
    32,
    79,
    83,
    32,
    88,
    41,
  ];
  static const List<int> _iosVerUnits = <int>[
    32,
    86,
    101,
    114,
    115,
    105,
    111,
    110,
    47,
  ];
  static const List<int> _iosSafariUnits = <int>[
    32,
    77,
    111,
    98,
    105,
    108,
    101,
    47,
    49,
    53,
    69,
    49,
    52,
    56,
    32,
    83,
    97,
    102,
    97,
    114,
    105,
    47,
  ];
}
