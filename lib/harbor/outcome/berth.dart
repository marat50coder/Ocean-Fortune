enum TideMemory {
  idle,
  current,
  shore;

  String get stamp => switch (this) {
    TideMemory.idle => 'idle',
    TideMemory.current => 'current',
    TideMemory.shore => 'shore',
  };

  static TideMemory fromStamp(String? raw) => switch (raw) {
    'current' || 'tide' => TideMemory.current,
    'shore' || 'catch' => TideMemory.shore,
    _ => TideMemory.idle,
  };
}

class TideReply {
  const TideReply({
    required this.approved,
    this.url,
    this.expiresAt,
    this.note,
  });

  factory TideReply.fromMap(Map<String, dynamic> json) {
    final dynamic rawExpiry = json['expires'];
    return TideReply(
      approved: json['ok'] == true,
      url: json['url'] is String ? json['url'] as String : null,
      expiresAt: rawExpiry is num
          ? rawExpiry.toInt()
          : int.tryParse(rawExpiry?.toString() ?? ''),
      note: json['message']?.toString(),
    );
  }

  factory TideReply.declined(String note) =>
      TideReply(approved: false, note: note);

  final bool approved;
  final String? url;
  final int? expiresAt;
  final String? note;

  bool get hasHarbor => approved && url != null && url!.isNotEmpty;
}

sealed class Berth {
  const Berth();
}

final class CatchBerth extends Berth {
  const CatchBerth();
}

final class TideBerth extends Berth {
  const TideBerth(this.url, {this.fromWake = false});

  final String url;
  final bool fromWake;
}

final class DryBerth extends Berth {
  const DryBerth({required this.backToCatch});

  final bool backToCatch;
}
