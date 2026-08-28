import 'package:http/http.dart' as http;

import 'craft_badge.dart';

class TideCourier extends http.BaseClient {
  TideCourier();

  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['User-Agent'] = CraftBadge.userAgent;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

final TideCourier tideCourier = TideCourier();
