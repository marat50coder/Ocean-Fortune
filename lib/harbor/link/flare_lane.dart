import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'tide_courier.dart';
import 'vault_chest.dart';

const String kFlareLaneId = 'net_cast_berth';
const String kFlareLaneTitle = 'Tide notices';
const String _glyph = '@drawable/ic_notification';

const AndroidNotificationChannel _lane = AndroidNotificationChannel(
  kFlareLaneId,
  kFlareLaneTitle,
  description: 'Harbor news and offers',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
  showBadge: true,
);

const List<String> _urlKeys = <String>[
  'url',
  'deep_link',
  'deeplink',
  'target',
  'link',
  'landing',
  'click_url',
  'href',
];

const List<String> _nestedBoxes = <String>['payload', 'data', 'aps'];

/// Cold-start / killed-app taps land here. Must be registered from [main]
/// before [runApp].
@pragma('vm:entry-point')
Future<void> harborFlareBackground(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {}
  if (message.notification != null) return;
  await postFlareTray(message);
}

String? pluckFlareUrl(Map<String, dynamic> data) {
  for (final MapEntry<String, dynamic> entry in data.entries) {
    if (!_urlKeys.contains(entry.key.toLowerCase())) continue;
    final Object? value = entry.value;
    if (value is String && value.trim().isNotEmpty) {
      final String trimmed = value.trim();
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
        return trimmed;
      }
    }
  }
  for (final String box in _nestedBoxes) {
    final Object? nested = data[box];
    if (nested is Map) {
      final String? found = pluckFlareUrl(Map<String, dynamic>.from(nested));
      if (found != null) return found;
    } else if (nested is String && nested.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(nested);
        if (decoded is Map) {
          final String? found = pluckFlareUrl(
            Map<String, dynamic>.from(decoded),
          );
          if (found != null) return found;
        }
      } catch (_) {}
    }
  }
  return null;
}

Future<void> postFlareTray(RemoteMessage message) async {
  final RemoteNotification? note = message.notification;
  final String? title =
      note?.title ??
      message.data['title'] as String? ??
      message.data['Title'] as String?;
  final String? body =
      note?.body ??
      message.data['body'] as String? ??
      message.data['Body'] as String?;
  if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
    return;
  }

  final FlutterLocalNotificationsPlugin tray =
      FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings android = AndroidInitializationSettings(
    _glyph,
  );
  await tray.initialize(const InitializationSettings(android: android));

  if (Platform.isAndroid) {
    final AndroidFlutterLocalNotificationsPlugin? plugin = tray
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await plugin?.createNotificationChannel(_lane);
  }

  AndroidNotificationDetails? details;
  final String? picture =
      note?.android?.imageUrl ?? message.data['image'] as String?;
  if (picture != null && picture.isNotEmpty) {
    final Uint8List? bytes = await _pullPicture(picture);
    if (bytes != null) {
      details = AndroidNotificationDetails(
        kFlareLaneId,
        kFlareLaneTitle,
        importance: Importance.max,
        priority: Priority.max,
        icon: _glyph,
        styleInformation: BigPictureStyleInformation(
          ByteArrayAndroidBitmap(bytes),
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        ),
      );
    }
  }

  details ??= const AndroidNotificationDetails(
    kFlareLaneId,
    kFlareLaneTitle,
    importance: Importance.max,
    priority: Priority.max,
    icon: _glyph,
    channelShowBadge: true,
  );

  await tray.show(
    (note?.hashCode ?? message.hashCode) & 0x7fffffff,
    title,
    body,
    NotificationDetails(android: details),
    payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
  );
}

Future<Uint8List?> _pullPicture(String url) async {
  try {
    final dynamic res = await tideCourier
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 11));
    if (res.statusCode == 200) return res.bodyBytes as Uint8List;
  } catch (_) {}
  return null;
}

class FlareLane {
  FlareLane(this._chest);

  final VaultChest _chest;
  final FlutterLocalNotificationsPlugin _tray =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _bus;
  String? _token;
  bool _lit = false;
  Future<void>? _lighting;

  final Queue<String> _spool = Queue<String>();
  void Function(String url)? _sink;
  void Function(String token)? onTokenShift;

  String? get token => _token;

  void Function(String url)? get onWarmUrl => _sink;
  set onWarmUrl(void Function(String url)? cb) {
    _sink = cb;
    if (cb == null) return;
    while (_spool.isNotEmpty) {
      cb(_spool.removeFirst());
    }
  }

  /// Parks the cold-tap URL before returning. Token fetch may continue
  /// after this completes so [HarborPilot] can consume the wake URL.
  Future<void> light() {
    if (_lit) return Future<void>.value();
    return _lighting ??= _kindle().whenComplete(() {
      if (!_lit) _lighting = null;
    });
  }

  Future<void> _kindle() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _bus = FirebaseMessaging.instance;
      try {
        await _bus!.setAutoInitEnabled(true);
      } catch (_) {}

      await _prepareTray();
      await _ingestLaunchTap();

      final RemoteMessage? initial = await _bus!.getInitialMessage().timeout(
        const Duration(seconds: 4),
        onTimeout: () => null,
      );
      if (initial != null) await _parkCold(initial);

      FirebaseMessaging.onMessage.listen(_onFront);
      FirebaseMessaging.onMessageOpenedApp.listen(_onWarm);
      _bus!.onTokenRefresh.listen((String next) {
        _token = next;
        onTokenShift?.call(next);
      });

      _lit = true;

      unawaited(_fetchToken());
    } catch (_) {}
  }

  Future<void> _fetchToken() async {
    if (_bus == null) return;
    for (int step = 0; step < 3; step++) {
      try {
        final String? next = await _bus!.getToken().timeout(
          const Duration(seconds: 8),
        );
        if (next != null && next.isNotEmpty) {
          _token = next;
          onTokenShift?.call(next);
          return;
        }
      } catch (_) {}
      await Future<void>.delayed(Duration(milliseconds: 350 * (step + 1)));
    }
  }

  Future<void> _prepareTray() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings(
      _glyph,
    );
    const DarwinInitializationSettings ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _tray.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (NotificationResponse r) {
        final String? url = _urlFromPayload(r.payload);
        if (url != null) _handWarm(url);
      },
    );

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _tray
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_lane);
    }
  }

  Future<void> _ingestLaunchTap() async {
    try {
      final NotificationAppLaunchDetails? launch = await _tray
          .getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp != true) return;
      final String? url = _urlFromPayload(
        launch!.notificationResponse?.payload,
      );
      if (url != null) await _chest.stashWake(url);
    } catch (_) {}
  }

  String? _urlFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final String trimmed = payload.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    try {
      final Object? decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        return pluckFlareUrl(Map<String, dynamic>.from(decoded));
      }
      if (decoded is String) {
        final String inner = decoded.trim();
        if (inner.startsWith('http://') || inner.startsWith('https://')) {
          return inner;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> requestInvite() async {
    if (_bus == null) return false;

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _tray
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      try {
        await androidPlugin?.requestNotificationsPermission();
      } catch (_) {}
    }

    final NotificationSettings settings = await _bus!.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    final AuthorizationStatus status = settings.authorizationStatus;
    final bool granted =
        status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
    await _chest.markInviteGranted(granted);
    if (status == AuthorizationStatus.denied) {
      await _chest.markInviteBlockedByOs();
    }
    return granted;
  }

  void _onFront(RemoteMessage message) {
    unawaited(postFlareTray(message));
  }

  Future<void> _parkCold(RemoteMessage message) async {
    final String? url = pluckFlareUrl(message.data);
    if (url == null || url.isEmpty) return;
    await _chest.stashWake(url);
  }

  void _onWarm(RemoteMessage message) {
    final String? url = pluckFlareUrl(message.data);
    if (url == null || url.isEmpty) return;
    _handWarm(url);
  }

  void _handWarm(String url) {
    final void Function(String url)? cb = _sink;
    if (cb != null) {
      cb(url);
      return;
    }
    _spool.add(url);
    unawaited(_chest.stashWake(url));
  }
}
