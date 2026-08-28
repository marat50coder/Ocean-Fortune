import 'package:flutter/material.dart';

import '../constants/harbor_anchors.dart';
import '../link/flare_lane.dart';
import '../link/vault_chest.dart';
import 'chrome_veil.dart';
import 'gate_art.dart';
import 'tide_pills.dart';
import 'tide_portal.dart';

class FlareInvite extends StatefulWidget {
  const FlareInvite({
    super.key,
    required this.chest,
    required this.flares,
    required this.destinationUrl,
  });

  final VaultChest chest;
  final FlareLane flares;
  final String destinationUrl;

  @override
  State<FlareInvite> createState() => _FlareInviteState();
}

class _FlareInviteState extends State<FlareInvite> {
  @override
  void initState() {
    super.initState();
    hideSystemChrome();
  }

  Future<void> _accept() async {
    final bool granted = await widget.flares.requestInvite();
    if (!granted) {
      await widget.chest.writeInviteSnooze(_snoozeAt());
    }
    if (mounted) _goHarbor();
  }

  Future<void> _skip() async {
    await widget.chest.writeInviteSnooze(_snoozeAt());
    if (mounted) _goHarbor();
  }

  int _snoozeAt() =>
      DateTime.now().millisecondsSinceEpoch ~/ 1000 +
      HarborAnchors.inviteSnoozeSeconds;

  void _goHarbor() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TidePortal(
          url: widget.destinationUrl,
          chest: widget.chest,
          flares: widget.flares,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final bool wide =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final String art = wide ? GateArt.notifyWide : GateArt.notifyTall;
    final double acceptW = wide
        ? size.width * 0.255
        : (size.width * 0.72).clamp(220.0, 380.0);
    final double skipW = wide ? acceptW : acceptW * 0.88;
    // Landscape: both pills sit on the Skip row, 25% smaller than the
    // previous 0.34 × 54 overlay.
    final double pillH = wide ? 40.0 : 54.0;
    final double skipH = wide ? 40.0 : 48.0;

    return Scaffold(
      backgroundColor: const Color(0xFF07101C),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            art,
            fit: BoxFit.cover,
            width: size.width,
            height: size.height,
          ),
          Positioned(
            left: wide ? size.width * 0.08 : size.width * 0.08,
            right: wide ? size.width * 0.08 : size.width * 0.08,
            bottom: wide ? size.height * 0.06 : size.height * 0.08,
            child: wide
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AmberPill(
                        label: 'Accept',
                        compact: true,
                        width: acceptW,
                        height: pillH,
                        onPressed: _accept,
                      ),
                      const SizedBox(width: 14),
                      TealPill(
                        label: 'Skip',
                        compact: true,
                        width: skipW,
                        height: skipH,
                        onPressed: _skip,
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AmberPill(
                        label: 'Accept',
                        width: acceptW,
                        height: pillH,
                        onPressed: _accept,
                      ),
                      const SizedBox(height: 16),
                      TealPill(
                        label: 'Skip',
                        width: skipW,
                        height: skipH,
                        onPressed: _skip,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
