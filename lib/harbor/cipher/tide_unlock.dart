import 'dart:convert';
import 'dart:typed_data';

/// DJB2-xor fold + MSVC LCG keystream. Distinct family from FNV-LCG
/// and glibc-LCG siblings; salt and stream length are unique here.
const List<int> _mixSeed = <int>[
  0x4E,
  0x91,
  0x2C,
  0xD8,
  0x07,
  0xB3,
  0x5A,
  0xE1,
  0x6F,
  0x18,
  0xC4,
  0x33,
  0x9A,
  0x0D,
  0x72,
  0xF5,
  0x26,
  0xBB,
  0x48,
];

const int _waveWidth = 41;

int _foldSeed(List<int> raw) {
  int acc = 0xA5F1C3E9;
  for (final int unit in raw) {
    acc = ((acc * 33) ^ unit) & 0xFFFFFFFF;
  }
  return acc == 0 ? 0x7F4A3B21 : acc;
}

Uint8List _waveBytes() {
  int cursor = _foldSeed(_mixSeed);
  final Uint8List wave = Uint8List(_waveWidth);
  var waveIx = 0;
  while (waveIx < _waveWidth) {
    cursor = (cursor * 214013 + 2531011) & 0xFFFFFFFF;
    wave[waveIx] = (cursor >> 16) & 0xFF;
    waveIx += 1;
  }
  return wave;
}

final Uint8List _wave = _waveBytes();

String unveilCargo(List<int> sealed) {
  if (sealed.isEmpty) return '';
  final Uint8List plain = Uint8List(sealed.length);
  for (var i = 0; i < sealed.length; i++) {
    plain[i] = (sealed[i] ^ _wave[i % _waveWidth]) & 0xFF;
  }
  return utf8.decode(plain);
}
