import 'vault_chest.dart';

class WakeHint {
  WakeHint._();

  static Future<String?> take(VaultChest chest) => chest.takeWake();
}
