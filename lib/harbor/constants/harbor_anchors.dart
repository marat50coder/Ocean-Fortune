import 'sealed_cargo.dart';

abstract final class HarborAnchors {
  static const String applicationId = 'com.oceanfortune.oceanfortunegame';
  static const String marketId = 'com.oceanfortune.oceanfortunegame';
  static const String displayName = 'Ocean Fortune';
  static const String storeNumericId = '';

  /// Skip-invite cooldown. 2d 21h 57m — a 3-day clock skip
  /// still re-shows the invite.
  static const int inviteSnoozeSeconds = 251820;

  /// Organic first-callback rescue pause. Range 4–12.
  static const int windRescueSeconds = 11;

  /// Verdict POST cap. Range 10–25.
  static const int tideAskSeconds = 17;

  /// First-install attribution wait. Range 20–40.
  static const int maidenSignalSeconds = 29;

  /// Returning attribution wait. Range 3–10.
  static const int revisitSignalSeconds = 5;

  /// Deep-link wait. Range 3–8.
  static const int wakeWaitSeconds = 7;

  /// DNS lookup cap. Range 4–9.
  static const int reachSeconds = 8;

  /// Connectivity-drop debounce. Range 500–1200.
  static const int dropSettleMs = 829;

  /// Main-frame redirect-loop retries. Range 1–5.
  static const int loopRetries = 2;

  /// Cached destination lifetime. Range 3–14 days; this build uses 11.
  static const int cachedTideSeconds = 11 * 24 * 60 * 60;

  static String get endpointUrl => openHarborEndpoint();
  static String get windKey => openWindKey();
  static String get flareProject => openFlareProject();

  static List<String> get reachHosts => <String>[openDnsA(), openDnsB()];

  static String get storeId {
    if (storeNumericId.isNotEmpty) return 'id$storeNumericId';
    return marketId;
  }

  static bool get courseReady => endpointUrl.isNotEmpty;
}
