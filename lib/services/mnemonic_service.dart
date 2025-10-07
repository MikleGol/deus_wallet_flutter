import 'package:bip39/bip39.dart' as bip39;

class MnemonicService {
  String generate({int strength = 128}) {
    return bip39.generateMnemonic(strength: strength);
  }

  bool validate(String mnemonic) {
    return bip39.validateMnemonic(mnemonic.trim().toLowerCase());
  }

  // Derivation (BIP44/49/84, SLIP-44 etc.) will be added in Stage 2 with per-chain key derivation.
}
