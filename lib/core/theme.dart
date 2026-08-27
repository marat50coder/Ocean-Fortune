import 'package:flutter/material.dart';

class Ocean {
  static const deep = Color(0xFF041E42);
  static const navy = Color(0xFF0B3A67);
  static const teal = Color(0xFF0E6C7A);
  static const aqua = Color(0xFF1AD4E0);
  static const cyan = Color(0xFF7CFFF0);
  static const sand = Color(0xFFF3D39A);
  static const gold = Color(0xFFFFC938);
  static const goldDark = Color(0xFFC47A12);
  static const green = Color(0xFF3CCB4E);
  static const greenDark = Color(0xFF1F8A32);
  static const red = Color(0xFFE4454A);
  static const panel = Color(0xE6123A62);
  static const panelSolid = Color(0xFF123A62);
  static const text = Color(0xFFF4FBFF);
  static const textDark = Color(0xFF12315A);

  static const title = TextStyle(
    fontFamily: 'Fredoka',
    fontWeight: FontWeight.w700,
    color: text,
    letterSpacing: 0.4,
    shadows: [Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2))],
  );

  static const body = TextStyle(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.w700,
    color: text,
  );

  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deep,
      colorScheme: ColorScheme.fromSeed(
        seedColor: aqua,
        brightness: Brightness.dark,
      ),
      fontFamily: 'Nunito',
      splashFactory: InkRipple.splashFactory,
    );
  }
}

String money(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return n < 0 ? '-$buf' : buf.toString();
}
