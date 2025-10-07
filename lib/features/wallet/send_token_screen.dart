import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import '../../models/token.dart';
import '../../core/tokens.dart';
import '../../services/network/erc20_service.dart';
import '../../services/network/evm_tx_service.dart';
import '../../services/secure_store.dart';

class SendTokenScreen extends StatefulWidget {
  final String fromAddress;
  const SendTokenScreen({super.key, required this.fromAddress});

  @override
  State<SendTokenScreen> createState() => _SendTokenScreenState();
}

class _SendTokenScreenState extends State<SendTokenScreen> {
  final _to = TextEditingController();
  final _amount = TextEditingController();
  Token? _selected = DefaultTokens.ethMainnet.first;
  final _erc20 = Erc20Service();
  int? _decimals;
  bool _loadingMeta = false;
  bool _sending = false;
  String? _error;
  String? _hash;

  @override
  void initState() {
    super.initState();
    _loadDecimals();
  }

  Future<void> _loadDecimals() async {
    setState(() { _loadingMeta = true; _error = null; });
    try {
      final d = await _erc20.decimals(_selected!.contract);
      setState(() { _decimals = d; });
    } catch (e) {
      setState(() { _error = 'Failed to load token metadata: $e'; });
    } finally {
      setState(() { _loadingMeta = false; });
    }
  }

  Future<void> _send() async {
    setState(() { _sending = true; _error = null; _hash = null; });
    try {
      if (_selected == null) throw Exception('Select a token');
      final to = _to.text.trim();
      final addr = EthereumAddress.fromHex(to);
      final amount = double.parse(_amount.text.trim());
      if (amount <= 0) throw Exception('Amount must be > 0');

      final mnemonic = await SecureStore().readSeed();
      if (mnemonic == null) { throw Exception('No wallet seed'); }

      final tx = await EvmTxService().sendErc20(
        mnemonic: mnemonic,
        tokenContractHex: _selected!.contract,
        toHex: addr.hex,
        amountTokens: amount,
        decimals: _decimals ?? 18,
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
      appBar: AppBar(title: const Text('Send Token')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<Token>(
              value: _selected,
              items: DefaultTokens.ethMainnet.map((t) => DropdownMenuItem(
                value: t, child: Text('${t.symbol} — ${t.name}'),
              )).toList(),
              onChanged: (v) { setState(() { _selected = v; }); _loadDecimals(); },
              decoration: const InputDecoration(labelText: 'Token'),
            ),
            const SizedBox(height: 12),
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
              decoration: InputDecoration(
                labelText: _selected?.symbol ?? 'Amount',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: (_sending || _loadingMeta) ? null : _send,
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
