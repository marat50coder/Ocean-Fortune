import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const List<int> _mixSeed = <int>[
  0x4E, 0x91, 0x2C, 0xD8, 0x07, 0xB3, 0x5A, 0xE1,
  0x6F, 0x18, 0xC4, 0x33, 0x9A, 0x0D, 0x72, 0xF5,
  0x26, 0xBB, 0x48,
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
  for (var slot = 0; slot < _waveWidth; slot++) {
    cursor = (cursor * 214013 + 2531011) & 0xFFFFFFFF;
    wave[slot] = (cursor >> 16) & 0xFF;
  }
  return wave;
}

List<int> seal(String plain) {
  if (plain.isEmpty) return const <int>[];
  final Uint8List wave = _waveBytes();
  final List<int> src = utf8.encode(plain);
  final Uint8List out = Uint8List(src.length);
  for (var i = 0; i < src.length; i++) {
    out[i] = (src[i] ^ wave[i % _waveWidth]) & 0xFF;
  }
  return out;
}

String unveil(List<int> sealed) {
  if (sealed.isEmpty) return '';
  final Uint8List wave = _waveBytes();
  final Uint8List plain = Uint8List(sealed.length);
  for (var i = 0; i < sealed.length; i++) {
    plain[i] = (sealed[i] ^ wave[i % _waveWidth]) & 0xFF;
  }
  return utf8.decode(plain);
}

String fmt(List<int> bytes) {
  if (bytes.isEmpty) return '<int>[]';
  final StringBuffer buf = StringBuffer('<int>[');
  for (var i = 0; i < bytes.length; i++) {
    if (i % 12 == 0) buf.write('\n  ');
    buf.write('0x${bytes[i].toRadixString(16).toUpperCase().padLeft(2, '0')}');
    if (i != bytes.length - 1) buf.write(', ');
  }
  buf.write(',\n]');
  return buf.toString();
}

void main() {
  const Map<String, String> cargo = <String, String>{
    'endpoint': 'https://oceannfortune.store/config.php',
    'gcd': 'https://gcdsdk.appsflyer.com/install_data/v4.0/',
    'af': '9KPbGCQTMU7MZ9X9gHXhqY',
    'fcm': '473266475931',
    'uaProduct': 'Mozilla/5.0',
    'uaLinux': '(Linux; Android',
    'uaBuild': ' Build/',
    'uaClose': ')',
    'uaEngine': ' AppleWebKit/',
    'uaTail': ' (KHTML, like Gecko)',
    'uaChrome': ' Chrome/',
    'uaSafari': ' Mobile Safari/',
    'chrome': '138.0.7204.183',
    'webkit': '537.36',
    'appIdTok': 'appid/',
    'appNameTok': 'appname/',
    'appName': 'OceanFortune',
    'dnsA': 'iana.org',
    'dnsB': 'rfc-editor.org',
    'packAf': 'af_id',
    'packBundle': 'bundle_id',
    'packPush': 'push_token',
    'packFire': 'firebase_project_id',
    'packStore': 'store_id',
    'packOs': 'os',
    'packLocale': 'locale',
    'packAfStatus': 'af_status',
    'packOrganic': 'Organic',
    'jsSafe': r'''(function(){if(window.__berthCssNudge)return;window.__berthCssNudge=1;var root=document.documentElement;var keys=['--safe-area-inset-top','--safe-area-inset-right','--safe-area-inset-bottom','--safe-area-inset-left','--sat','--sab','--sal','--safe-top','--safe-bottom','--safe-left','--safe-right'];for(var i=0;i<keys.length;i++){root.style.setProperty(keys[i],'0px','important');}var heads=document.querySelectorAll('.gameview-mobile-header,.app-header,.js-safe-top,.site-header');for(var j=0;j<heads.length;j++){heads[j].style.setProperty('padding-top','0','important');heads[j].style.setProperty('margin-top','0','important');}})();''',
    'jsKb': r'''(function(){if(window.__berthKbLift===true)return;window.__berthKbLift=true;function isField(el){if(!el)return false;if(el.isContentEditable)return true;var tag=(el.tagName||'').toUpperCase();return tag==='INPUT'||tag==='TEXTAREA'||tag==='SELECT';}function dock(){var el=document.activeElement;if(!isField(el))return;var vv=window.visualViewport;if(vv){var box=el.getBoundingClientRect();var floor=vv.offsetTop+vv.height;if(box.bottom>floor-28||box.top<vv.offsetTop){el.scrollIntoView({block:'nearest',inline:'nearest'});}}else{el.scrollIntoView({block:'nearest',inline:'nearest'});}}document.addEventListener('focusin',function(ev){if(isField(ev.target))setTimeout(dock,300);});if(window.visualViewport){var last=window.visualViewport.height;window.visualViewport.addEventListener('resize',function(){var now=window.visualViewport.height;if(now<last)setTimeout(dock,130);last=now;});}})();''',
    'jsSkin': r'''(function(){if(window.__berthScrollCoat)return;window.__berthScrollCoat=1;var node=document.createElement('style');node.setAttribute('data-berth','scroll');node.textContent='html{overscroll-behavior-y:none;}::-webkit-scrollbar{width:5px;height:5px;}::-webkit-scrollbar-thumb{background:rgba(20,40,60,.45);border-radius:8px;}';document.documentElement.appendChild(node);})();''',
  };

  final Map<String, List<int>> sealed = <String, List<int>>{};
  cargo.forEach((String key, String value) {
    final List<int> bytes = seal(value);
    sealed[key] = bytes;
    final String back = unveil(bytes);
    if (back != value) {
      stderr.writeln('MISMATCH $key');
      exit(2);
    }
    stdout.writeln('OK $key ${bytes.length}');
  });

  final String dart = '''
import '../cipher/tide_unlock.dart';

const List<int> _endpointUrl = ${fmt(sealed['endpoint']!)};
const List<int> _gcdRoot = ${fmt(sealed['gcd']!)};
const List<int> _windKey = ${fmt(sealed['af']!)};
const List<int> _flareProject = ${fmt(sealed['fcm']!)};

const List<int> _uaHead = ${fmt(sealed['uaProduct']!)};
const List<int> _uaLinux = ${fmt(sealed['uaLinux']!)};
const List<int> _uaBuild = ${fmt(sealed['uaBuild']!)};
const List<int> _uaClose = ${fmt(sealed['uaClose']!)};
const List<int> _uaEngine = ${fmt(sealed['uaEngine']!)};
const List<int> _uaTail = ${fmt(sealed['uaTail']!)};
const List<int> _uaChrome = ${fmt(sealed['uaChrome']!)};
const List<int> _uaSafari = ${fmt(sealed['uaSafari']!)};
const List<int> _chromeVer = ${fmt(sealed['chrome']!)};
const List<int> _webkitVer = ${fmt(sealed['webkit']!)};
const List<int> _idMark = ${fmt(sealed['appIdTok']!)};
const List<int> _nameMark = ${fmt(sealed['appNameTok']!)};
const List<int> _displayMark = ${fmt(sealed['appName']!)};
const List<int> _dnsA = ${fmt(sealed['dnsA']!)};
const List<int> _dnsB = ${fmt(sealed['dnsB']!)};
const List<int> _packAf = ${fmt(sealed['packAf']!)};
const List<int> _packBundle = ${fmt(sealed['packBundle']!)};
const List<int> _packPush = ${fmt(sealed['packPush']!)};
const List<int> _packFire = ${fmt(sealed['packFire']!)};
const List<int> _packStore = ${fmt(sealed['packStore']!)};
const List<int> _packOs = ${fmt(sealed['packOs']!)};
const List<int> _packLocale = ${fmt(sealed['packLocale']!)};
const List<int> _packAfStatus = ${fmt(sealed['packAfStatus']!)};
const List<int> _packOrganic = ${fmt(sealed['packOrganic']!)};

const List<int> _jsSafe = ${fmt(sealed['jsSafe']!)};
const List<int> _jsKb = ${fmt(sealed['jsKb']!)};
const List<int> _jsSkin = ${fmt(sealed['jsSkin']!)};

String openHarborEndpoint() => unveilCargo(_endpointUrl);
String openGcdRoot() => unveilCargo(_gcdRoot);
String openWindKey() => unveilCargo(_windKey);
String openFlareProject() => unveilCargo(_flareProject);

String openUaHead() => unveilCargo(_uaHead);
String openUaLinux() => unveilCargo(_uaLinux);
String openUaBuild() => unveilCargo(_uaBuild);
String openUaClose() => unveilCargo(_uaClose);
String openUaEngine() => unveilCargo(_uaEngine);
String openUaTail() => unveilCargo(_uaTail);
String openUaChrome() => unveilCargo(_uaChrome);
String openUaSafari() => unveilCargo(_uaSafari);
String openChromeVer() => unveilCargo(_chromeVer);
String openWebkitVer() => unveilCargo(_webkitVer);
String openIdMark() => unveilCargo(_idMark);
String openNameMark() => unveilCargo(_nameMark);
String openDisplayMark() => unveilCargo(_displayMark);
String openDnsA() => unveilCargo(_dnsA);
String openDnsB() => unveilCargo(_dnsB);
String openPackAf() => unveilCargo(_packAf);
String openPackBundle() => unveilCargo(_packBundle);
String openPackPush() => unveilCargo(_packPush);
String openPackFire() => unveilCargo(_packFire);
String openPackStore() => unveilCargo(_packStore);
String openPackOs() => unveilCargo(_packOs);
String openPackLocale() => unveilCargo(_packLocale);
String openPackAfStatus() => unveilCargo(_packAfStatus);
String openPackOrganic() => unveilCargo(_packOrganic);

String openJsSafe() => unveilCargo(_jsSafe);
String openJsKb() => unveilCargo(_jsKb);
String openJsSkin() => unveilCargo(_jsSkin);

String openGcdCall(String applicationId, String deviceId) {
  final String root = openGcdRoot();
  if (root.isEmpty) return '';
  return '\$root\$applicationId?devkey=\${openWindKey()}&device_id=\$deviceId';
}
''';

  File('lib/harbor/constants/sealed_cargo.dart').writeAsStringSync(dart);
}
