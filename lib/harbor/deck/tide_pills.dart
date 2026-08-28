import 'package:flutter/material.dart';

class AmberPill extends StatefulWidget {
  const AmberPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
    this.height = 54,
    this.compact = false,
    this.tones = const <Color>[Color(0xFFF2C15A), Color(0xFFB56A14)],
    this.ink = const Color(0xFF1A1206),
  });

  final String label;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final bool compact;
  final List<Color> tones;
  final Color ink;

  @override
  State<AmberPill> createState() => _AmberPillState();
}

class _AmberPillState extends State<AmberPill> {
  double _press = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _press = 0.96),
      onTapCancel: () => setState(() => _press = 1),
      onTapUp: (_) {
        setState(() => _press = 1);
        widget.onPressed();
      },
      child: AnimatedScale(
        scale: _press,
        duration: const Duration(milliseconds: 80),
        child: Container(
          width: widget.width,
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.tones,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFF8E7B0).withValues(alpha: 0.85),
              width: 1.6,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x66081420),
                offset: Offset(0, 4),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: widget.ink,
                  fontSize: widget.compact ? 16 : 18,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: 0.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TealPill extends StatelessWidget {
  const TealPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
    this.height = 48,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AmberPill(
      label: label,
      onPressed: onPressed,
      width: width,
      height: height,
      compact: compact,
      tones: const <Color>[Color(0xFF3E8F8A), Color(0xFF1D4A52)],
      ink: const Color(0xFFF6F1E4),
    );
  }
}
