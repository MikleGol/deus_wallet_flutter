import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import '../../services/network/evm_tx_service.dart';
import '../../services/secure_store.dart';

class SendEthScreen extends StatefulWidget {
  final String fromAddress;
  const SendEthScreen({super.key, required this.fromAddress});

  @override
  State<SendEthScreen> createState() => _SendEthScreenState();
}

class _SendEthScreenState extends State<SendEthScreen> {
  final _to = TextEditingController();
  final _amount = TextEditingController();
  bool _sending = false;
  String? _error;
  String? _hash;

  Future<void> _send() async {
    setState(() { _sending = true; _error = null; _hash = null; });
    try {
      final to = _to.text.trim();
      final addr = EthereumAddress.fromHex(to);
      final amount = double.parse(_amount.text.trim());
      if (amount <= 0) throw Exception('Amount must be > 0');

      final mnemonic = await SecureStore().readSeed();
      if (mnemonic == null) { throw Exception('No wallet seed'); }

      final tx = await EvmTxService().sendEth(
        mnemonic: mnemonic,
        toHex: addr.hex,
        amountEth: amount,
      );

      setState(() { _hash = tx; });
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _sending = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send ETH')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _to,
              decoration: const InputDecoration(
                labelText: 'Recipient (0x...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount (ETH)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send),
              label: Text(_sending ? 'Sending...' : 'Send'),
            ),
            if (_error != null) Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
            if (_hash != null) Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SelectableText('Tx hash: $_hash'),
            ),
          ],
        ),
      ),
    );
  }
}
