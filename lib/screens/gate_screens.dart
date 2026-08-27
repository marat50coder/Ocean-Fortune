import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/audio.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

class WebPageScreen extends StatefulWidget {
  const WebPageScreen({super.key, required this.title, required this.url});
  final String title;
  final String url;

  @override
  State<WebPageScreen> createState() => _WebPageScreenState();
}

class _WebPageScreenState extends State<WebPageScreen> {
  late final WebViewController _c;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    final lightPage = widget.title == 'Privacy Policy';
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(lightPage ? const Color(0xFFFFFFFF) : Ocean.deep)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => setState(() => _progress = p / 100),
          onPageFinished: (_) async {
            if (!lightPage) return;
            await _c.runJavaScript(r'''
              (function(){
                var s = document.createElement('style');
                s.id = 'of-readable';
                s.textContent = 'html,body{background:#ffffff!important;color:#111111!important;} body,p,h1,h2,h3,h4,h5,h6,li,td,th,span,div,label{color:#111111!important;} a{color:#0b57d0!important;}';
                document.documentElement.appendChild(s);
                document.documentElement.style.background = '#ffffff';
                if (document.body) {
                  document.body.style.background = '#ffffff';
                  document.body.style.color = '#111111';
                }
              })();
            ''');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ocean.deep,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
              child: Row(
                children: [
                  RoundIconBtn(
                    icon: Icons.arrow_back,
                    onTap: () {
                      AudioHub.I.close();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: TitleBanner(widget.title, color: Colors.white)),
                ],
              ),
            ),
            if (_progress < 1)
              LinearProgressIndicator(
                value: _progress == 0 ? null : _progress,
                minHeight: 3,
                color: Ocean.gold,
                backgroundColor: Colors.white10,
              ),
            Expanded(child: WebViewWidget(controller: _c)),
          ],
        ),
      ),
    );
  }
}
