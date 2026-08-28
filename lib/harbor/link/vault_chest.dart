import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/harbor_anchors.dart';
import '../outcome/berth.dart';

const String _tag = 'k7w_';

class VaultChest {
  VaultChest({FlutterSecureStorage? secure})
    : _secure = secure ?? const FlutterSecureStorage();

  static const String _kMemory = '${_tag}mem';
  static const String _kHarbor = '${_tag}hz';
  static const String _kHarborTtl = '${_tag}hz_ttl';
  static const String _kInviteUntil = '${_tag}inv_until';
  static const String _kInviteOk = '${_tag}inv_ok';
  static const String _kInviteOs = '${_tag}inv_os';
  static const String _kWake = '${_tag}wake';
  static const String _kSheet = '${_tag}sheet';

  late final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  Future<void> warm() async {
    _prefs = await SharedPreferences.getInstance();
  }

  TideMemory get memory => TideMemory.fromStamp(_prefs.getString(_kMemory));

  Future<void> remember(TideMemory value) =>
      _prefs.setString(_kMemory, value.stamp);

  Future<String?> cachedHarbor() => _secure.read(key: _kHarbor);

  Future<void> keepHarbor(String url, int? expiresUnix) async {
    await _secure.write(key: _kHarbor, value: url);
    final int until =
        expiresUnix ?? (_nowSeconds() + HarborAnchors.cachedTideSeconds);
    await _prefs.setInt(_kHarborTtl, until);
  }

  bool get harborStale {
    final int? until = _prefs.getInt(_kHarborTtl);
    if (until == null) return true;
    return _nowSeconds() >= until;
  }

  bool get inviteGranted => _prefs.getBool(_kInviteOk) ?? false;

  Future<void> markInviteGranted(bool value) =>
      _prefs.setBool(_kInviteOk, value);

  bool get inviteBlockedByOs => _prefs.getBool(_kInviteOs) ?? false;

  Future<void> markInviteBlockedByOs() => _prefs.setBool(_kInviteOs, true);

  Future<void> writeInviteSnooze(int unixSeconds) =>
      _prefs.setInt(_kInviteUntil, unixSeconds);

  bool get shouldShowInvite {
    if (inviteGranted) return false;
    if (inviteBlockedByOs) return false;
    final int? until = _prefs.getInt(_kInviteUntil);
    if (until == null) return true;
    return _nowSeconds() >= until;
  }

  Future<void> stashWake(String? url) async {
    if (url == null || url.isEmpty) {
      await _secure.delete(key: _kWake);
    } else {
      await _secure.write(key: _kWake, value: url);
    }
  }

  Future<String?> takeWake() async {
    final String? url = await _secure.read(key: _kWake);
    if (url != null) await _secure.delete(key: _kWake);
    return url;
  }

  Future<void> keepSheet(String url) async {
    if (url.isEmpty) return;
    await _prefs.setString(_kSheet, url);
  }

  String? peekSheet() => _prefs.getString(_kSheet);

  static int _nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;
}
