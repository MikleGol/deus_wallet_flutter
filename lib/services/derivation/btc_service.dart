import 'dart:typed_data';
import 'package:bip39/bip39.dart' as bip39;
import 'package:coinslib/coinslib.dart' as btc;           // BIP32, ECPair, networks
import 'package:bech32/bech32.dart' as b32;
import 'package:hashlib/hashlib.dart' as hashlib;         // sha256, ripemd160

/// Native SegWit (P2WPKH) путь (BIP84)
class BtcDerivationService {
  // mainnet (для testnet: path = m/84'/1'/0'/0/0 и HRP = tb)
  static const String defaultPath = "m/84'/0'/0'/0/0";

  String deriveFirstBech32(
      String mnemonic, {
        String path = defaultPath,
        bool testnet = false,
      }) {
    final seed = bip39.mnemonicToSeed(mnemonic);
    final network = testnet ? btc.testnet : btc.bitcoin;

    // 1) root -> child
    final root = btc.BIP32.fromSeed(seed, network);
    final child = root.derivePath(path);

    // 2) приватный ключ может быть null → проверяем
    final priv = child.privateKey;
    if (priv == null) {
      throw StateError('No private key derived for path: $path');
    }

    // 3) пара ключей
    final keyPair = btc.ECPair.fromPrivateKey(priv, network: network);

    // 4) publicKey привести к Uint8List
    final Uint8List pubkey = Uint8List.fromList(keyPair.publicKey as List<int>);

    // 5) HASH160(pubkey) = RIPEMD160(SHA256(pubkey))
    final h160 = Uint8List.fromList(
      hashlib.ripemd160.convert(hashlib.sha256.convert(pubkey).bytes).bytes,
    );

    // 6) Bech32 (BIP173): HRP = 'bc'/'tb', version = 0, program = h160 (20 байт)
    final hrp = testnet ? 'tb' : 'bc';
    final seg = b32.Segwit(hrp, 0, h160);
    final addr = b32.segwit.encode(seg); // пример: bc1q...

    return addr;
  }
}
