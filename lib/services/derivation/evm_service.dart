import 'dart:typed_data';
import 'package:bip39/bip39.dart' as bip39;
import 'package:bip32/bip32.dart' as bip32;
import 'package:web3dart/crypto.dart' as w3c;
import 'package:web3dart/web3dart.dart';

class EvmDerivationService {
  // Default path for Ethereum
  static const String defaultPath = "m/44'/60'/0'/0/0";

  Future<EthereumAddress> deriveFirstAddress(String mnemonic, {String path = defaultPath}) async {
    final seed = bip39.mnemonicToSeed(mnemonic);
    final root = bip32.BIP32.fromSeed(seed);
    final child = root.derivePath(path);
    final priv = child.privateKey;
    if (priv == null) {
      throw StateError('No private key derived for path: $path');
    }
    final ethKey = EthPrivateKey.fromHex(w3c.bytesToHex(priv, include0x: true));
    return await ethKey.extractAddress();
  }
}
