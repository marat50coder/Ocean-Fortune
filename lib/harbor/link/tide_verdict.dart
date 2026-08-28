import 'dart:convert';

import '../constants/harbor_anchors.dart';
import '../outcome/berth.dart';
import 'tide_courier.dart';
import 'vault_chest.dart';

class TideVerdict {
  TideVerdict(this._chest);

  final VaultChest _chest;

  Future<TideReply> ask(Map<String, dynamic> body) async {
    final String endpoint = HarborAnchors.endpointUrl;
    if (endpoint.isEmpty) {
      return TideReply.declined('quay_unset');
    }

    try {
      final dynamic response = await tideCourier
          .post(
            Uri.parse(endpoint),
            headers: const <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: HarborAnchors.tideAskSeconds));

      if (response.statusCode != 200) {
        return TideReply.declined('http_${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map) return TideReply.declined('malformed');
      final TideReply reply = TideReply.fromMap(
        Map<String, dynamic>.from(decoded),
      );

      if (reply.hasHarbor) {
        await _chest.keepHarbor(reply.url!, reply.expiresAt);
      }
      return reply;
    } catch (e) {
      return TideReply.declined('network:$e');
    }
  }
}
