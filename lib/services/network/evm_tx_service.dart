import 'dart:math';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import '../derivation/evm_keys.dart';
import 'erc20_transfer_abi.dart';

class EvmTxService {
  Web3Client _client() => Web3Client(AppConfig.evmRpcUrl, http.Client());

  Future<String> sendEth({
    required String mnemonic,
    required String toHex,
    required double amountEth,
    String path = EvmKeys.defaultPath,
    int? chainId,
  }) async {
    final client = _client();
    try {
      final creds = EvmKeys.privateKeyFromMnemonic(mnemonic, path: path);
      final from = await creds.extractAddress();
      final to = EthereumAddress.fromHex(toHex);
      final amountWei = EtherAmount.fromUnitAndValue(EtherUnit.ether, (amountEth * 1e18).round());

      final gasPrice = await client.getGasPrice();
      final gasLimit = await client.estimateGas(
        sender: from,
        to: to,
        value: amountWei,
      );

      final txHash = await client.sendTransaction(
        creds,
        Transaction(
          from: from,
          to: to,
          value: amountWei,
          gasPrice: gasPrice,
          maxGas: gasLimit.toInt(),
        ),
        chainId: chainId ?? AppConfig.evmChainId,
      );
      return txHash;
    } finally {
      await client.dispose();
    }
  }

  Future<String> sendErc20({
    required String mnemonic,
    required String tokenContractHex,
    required String toHex,
    required double amountTokens,
    required int decimals,
    String path = EvmKeys.defaultPath,
    int? chainId,
  }) async {
    final client = _client();
    try {
      final creds = EvmKeys.privateKeyFromMnemonic(mnemonic, path: path);
      final from = await creds.extractAddress();
      final contractAddr = EthereumAddress.fromHex(tokenContractHex);
      final to = EthereumAddress.fromHex(toHex);

      final abi = ContractAbi.fromJson(erc20TransferAbi, 'ERC20');
      final contract = DeployedContract(abi, contractAddr);
      final fn = contract.function('transfer');

      final BigInt raw = BigInt.from((amountTokens * pow(10, decimals)).round());

      final gasPrice = await client.getGasPrice();
      final gasLimit = await client.estimateGas(
        sender: from,
        to: contractAddr,
        data: Transaction.callContract(
          contract: contract,
          function: fn,
          parameters: [to, raw],
        ).data,
      );

      final txHash = await client.sendTransaction(
        creds,
        Transaction.callContract(
          contract: contract,
          function: fn,
          parameters: [to, raw],
          gasPrice: gasPrice,
          maxGas: gasLimit.toInt(),
        ),
        chainId: chainId ?? AppConfig.evmChainId,
      );
      return txHash;
    } finally {
      await client.dispose();
    }
  }
}
