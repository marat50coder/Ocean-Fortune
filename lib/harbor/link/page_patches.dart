import 'package:webview_flutter/webview_flutter.dart';

import '../constants/sealed_cargo.dart';

class PagePatches {
  PagePatches._();

  static Future<void> apply(WebViewController controller) async {
    final List<String> bundle = <String>[
      openJsSafe(),
      openJsKb(),
      openJsSkin(),
    ];
    for (final String body in bundle) {
      if (body.isEmpty) continue;
      await controller.runJavaScript(body);
    }
  }
}
