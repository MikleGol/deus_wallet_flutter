import 'dart:math';
import 'package:web3dart/web3dart.dart';
import 'package:web3dart/crypto.dart' as w3c;
import '../../core/config.dart';
import 'package:http/http.dart' as http;
import 'erc20_abi.dart';

class Erc20Service {
  Web3Client get _client => Web3Client(AppConfig.evmRpcUrl, http.Client());

  DeployedContract _contract(String tokenAddress) {
    final abi = ContractAbi.fromJson(erc20Abi, 'ERC20');
    final address = EthereumAddress.fromHex(tokenAddress);
    return DeployedContract(abi, address);
  }

  Future<int> decimals(String tokenAddress) async {
    final c = _contract(tokenAddress);
    final f = c.function('decimals');
    final res = await _client.call(contract: c, function: f, params: []);
    // decimals is uint8 -> BigInt or int depending on decoder; coerce safely
    final v = res.first;
    if (v is int) return v;
    if (v is BigInt) return v.toInt();
    return int.parse(v.toString());
  }

  Future<String> symbol(String tokenAddress) async {
    final c = _contract(tokenAddress);
    final f = c.function('symbol');
    final res = await _client.call(contract: c, function: f, params: []);
    return res.first.toString();
  }

  Future<BigInt> rawBalance(String tokenAddress, EthereumAddress owner) async {
    final c = _contract(tokenAddress);
    final f = c.function('balanceOf');
    final res = await _client.call(contract: c, function: f, params: [owner]);
    final v = res.first;
    if (v is BigInt) return v;
    return BigInt.parse(v.toString());
  }

  double _bigIntToDouble(BigInt amount, int decimals) {
    if (decimals <= 0) return amount.toDouble();
    final div = BigInt.from(10).pow(decimals);
    if (div == BigInt.zero) return 0.0;
    final whole = amount ~/ div;       // целая часть
    final frac  = amount % div;        // остаток
    return whole.toDouble() + (frac.toDouble() / div.toDouble());
  }

  Future<double> balance(
      String tokenAddress,
      EthereumAddress owner, {
        int? knownDecimals,
      }) async {
    final d = knownDecimals ?? await decimals(tokenAddress);
    final raw = await rawBalance(tokenAddress, owner); // BigInt
    if (raw == BigInt.zero) return 0.0;
    return _bigIntToDouble(raw, d);
  }

}
