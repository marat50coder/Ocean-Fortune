import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/theme.dart';
import '../state/game_controller.dart';

class Sprite extends StatelessWidget {
  const Sprite(this.path, {super.key, this.width, this.height, this.fit = BoxFit.contain});
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
  }
}

class CoverBg extends StatelessWidget {
  const CoverBg(this.path, {super.key, this.alignment = Alignment.center});
  final String path;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Sprite(path, fit: BoxFit.cover),
    );
  }
}

class Vignette extends StatelessWidget {
  const Vignette({super.key, this.dark = 0.28});
  final double dark;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: dark),
                Colors.transparent,
                Colors.black.withValues(alpha: dark + 0.12),
              ],
              stops: const [0, 0.4, 1],
            ),
          ),
        ),
      ),
    );
  }
}

class OceanButton extends StatelessWidget {
  const OceanButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = Ocean.green,
    this.dark = Ocean.greenDark,
    this.width,
    this.height = 48,
    this.icon,
    this.fontSize = 20,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color dark;
  final double? width;
  final double height;
  final Widget? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: enabled
          ? () {
              AudioHub.I.click();
              AudioHub.I.haptic();
              onTap!();
            }
          : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height / 2),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(color, Colors.white, 0.22)!, color, dark],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.4),
            boxShadow: [
              BoxShadow(color: dark.withValues(alpha: 0.7), offset: const Offset(0, 4), blurRadius: 0),
              BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 12, offset: const Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Text(
                label,
                style: Ocean.title.copyWith(
                  fontSize: fontSize,
                  color: Colors.white,
                  shadows: const [Shadow(color: Colors.black45, blurRadius: 4)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OceanPanel extends StatelessWidget {
  const OceanPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.width,
    this.height,
  });
  final Widget child;
  final EdgeInsets padding;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF01A4E86), Color(0xE30C2E58)],
        ),
        border: Border.all(color: Ocean.cyan.withValues(alpha: 0.85), width: 2.4),
        boxShadow: [
          BoxShadow(color: Ocean.aqua.withValues(alpha: 0.35), blurRadius: 18, spreadRadius: 1),
          const BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }
}

class RoundIconBtn extends StatelessWidget {
  const RoundIconBtn({super.key, required this.icon, required this.onTap, this.size = 44, this.bg});
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AudioHub.I.click();
        onTap();
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bg ?? Ocean.navy.withValues(alpha: 0.92),
          border: Border.all(color: Ocean.gold, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Icon(icon, color: Ocean.gold, size: size * 0.5),
      ),
    );
  }
}

class CoinChip extends StatelessWidget {
  const CoinChip({super.key, required this.value, this.gem = false});
  final int value;
  final bool gem;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xDD0A2A4E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gem ? const Color(0xFF7AD7FF) : Ocean.gold, width: 1.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(gem ? Icons.diamond : Icons.monetization_on, color: gem ? const Color(0xFF7AD7FF) : Ocean.gold, size: 18),
          const SizedBox(width: 6),
          Text(money(value), style: Ocean.body.copyWith(fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }
}

class HudBar extends StatelessWidget {
  const HudBar({super.key, this.hold, this.holdMax, this.trailing});
  final int? hold;
  final int? holdMax;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameController>();
    return Row(
      children: [
        CoinChip(value: g.gold),
        const SizedBox(width: 8),
        if (hold != null && holdMax != null) ...[
          _Hold(hold: hold!, max: holdMax!),
          const SizedBox(width: 8),
        ],
        CoinChip(value: g.gems, gem: true),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

class _Hold extends StatelessWidget {
  const _Hold({required this.hold, required this.max});
  final int hold;
  final int max;

  @override
  Widget build(BuildContext context) {
    final t = (hold / max).clamp(0.0, 1.0);
    return Container(
      height: 34,
      width: 132,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xDD0A2A4E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF8BE0FF), width: 1.6),
      ),
      child: Row(
        children: [
          const Icon(Icons.inventory_2, color: Color(0xFFFFD37A), size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: t,
                minHeight: 8,
                backgroundColor: Colors.white12,
                color: t > 0.85 ? Ocean.red : Ocean.gold,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text('$hold/$max', style: Ocean.body.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key, this.style});
  final TextStyle? style;

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> {
  int n = 0;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() async {
    while (mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted) return;
      setState(() => n = (n + 1) % 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dots = n == 0 ? '' : List.filled(n, '.').join();
    return Text('Loading$dots', style: widget.style ?? Ocean.title.copyWith(fontSize: 28));
  }
}

class OceanProgressBar extends StatelessWidget {
  const OceanProgressBar({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final inner = (w - 10) * value.clamp(0.0, 1.0);
      return Container(
        height: 22,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xCC041428),
          border: Border.all(color: Ocean.cyan, width: 2),
          boxShadow: [BoxShadow(color: Ocean.aqua.withValues(alpha: 0.35), blurRadius: 10)],
        ),
        padding: const EdgeInsets.all(3),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: max(0, inner),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE27A), Color(0xFFFFC938), Color(0xFF1AD4E0)],
              ),
              boxShadow: const [BoxShadow(color: Color(0xAAFFC938), blurRadius: 8)],
            ),
          ),
        ),
      );
    });
  }
}

class TitleBanner extends StatelessWidget {
  const TitleBanner(this.text, {super.key, this.color = Ocean.gold});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Ocean.title.copyWith(
        fontSize: 28,
        color: color,
        shadows: const [Shadow(color: Colors.black87, blurRadius: 10, offset: Offset(0, 2))],
      ),
    );
  }
}

class SafePanel extends StatelessWidget {
  const SafePanel({
    super.key,
    required this.child,
    this.width = 560,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 12),
  });
  final Widget child;
  final double width;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height - 16;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width, maxHeight: maxH * 0.94),
      child: OceanPanel(
        padding: padding,
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

Future<void> showGoldAlert(BuildContext context) {
  HapticFeedback.heavyImpact();
  AudioHub.I.haptic();
  AudioHub.I.click();
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: OceanPanel(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Ocean.gold.withValues(alpha: 0.2),
                  border: Border.all(color: Ocean.gold, width: 2),
                ),
                child: const Icon(Icons.monetization_on, color: Ocean.gold, size: 36),
              ),
              const SizedBox(height: 10),
              Text(
                'NOT ENOUGH GOLD',
                textAlign: TextAlign.center,
                style: Ocean.title.copyWith(fontSize: 26, color: Ocean.gold),
              ),
              const SizedBox(height: 8),
              Text(
                'Complete an expedition and collect your haul,\nthen come back to upgrade.',
                textAlign: TextAlign.center,
                style: Ocean.body.copyWith(fontSize: 14, color: Colors.white70, height: 1.3),
              ),
              const SizedBox(height: 16),
              OceanButton(label: 'GOT IT', width: 180, onTap: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      );
    },
  );
}

class StarRow extends StatelessWidget {
  const StarRow(this.n, {super.key, this.size = 34});
  final int n;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final on = i < n;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Icon(
            on ? Icons.star_rounded : Icons.star_outline_rounded,
            color: on ? Ocean.gold : Colors.white24,
            size: size,
          ),
        );
      }),
    );
  }
}
