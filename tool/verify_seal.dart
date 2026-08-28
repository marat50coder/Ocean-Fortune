import '../lib/harbor/constants/sealed_cargo.dart';

void main() {
  final String endpoint = openHarborEndpoint();
  final String head = openUaHead();
  final String linux = openUaLinux();
  final String chrome = openChromeVer();
  final String id = openIdMark();
  final String name = openNameMark();
  final String display = openDisplayMark();
  final String js = openJsSafe();
  if (endpoint != 'https://oceannfortune.store/config.php') {
    throw StateError('endpoint $endpoint');
  }
  if (head.length != 11 || linux.length != 15) {
    throw StateError('ua fragments');
  }
  if (chrome != '138.0.7204.183') throw StateError('chrome');
  if (id.length != 6 || name.length != 8 || display != 'OceanFortune') {
    throw StateError('identity marks');
  }
  if (js.contains('padding-left') || js.contains('padding-right')) {
    throw StateError('safe-area overreach');
  }
  if (openWindKey().length != 22) throw StateError('wind');
  if (openFlareProject().length != 12) throw StateError('flare');
  // ignore: avoid_print
  print('seal ok');
}
