import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';
import '../../core/config.dart';

class EvmClient {
  static final EvmClient _singleton = EvmClient._internal();
  factory EvmClient() => _singleton;
  EvmClient._internal();

  Web3Client? _client;

  Web3Client get client {
    _client ??= Web3Client(AppConfig.evmRpcUrl, http.Client());
    return _client!;
  }

  Future<EtherAmount> getEthBalance(EthereumAddress address) async {
    return await client.getBalance(address);
  }

  Future<void> dispose() async {
    await _client?.dispose();
    _client = null;
  }
}
