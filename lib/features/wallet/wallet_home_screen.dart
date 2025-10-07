import 'dart:async';
import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';

// secure store / адреса
import '../../services/secure_store.dart';
import '../../models/address_info.dart';
import '../../services/derivation/evm_service.dart';
import '../../services/derivation/btc_service.dart';

// сеть / балансы / токены
import '../../core/config.dart';
import '../../services/network/evm_client.dart';
import '../../services/network/erc20_service.dart';
import '../../core/tokens.dart';
import '../../models/token.dart';

// экраны
import '../../services/security/auth_gate.dart';
import '../../services/security/set_pin_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../onboarding/onboarding_welcome_screen.dart';
import 'receive_screen.dart';
import 'send_eth_screen.dart';
import 'send_token_screen.dart';
import '../../services/network/btc_explorer_service.dart';

// security
import '../../services/security/lock_state.dart' as appsec;

class WalletHomeScreen extends StatefulWidget {
  const WalletHomeScreen({super.key});

  @override
  State<WalletHomeScreen> createState() => _WalletHomeScreenState();
}

class _WalletHomeScreenState extends State<WalletHomeScreen> {
  String? _seed;
  bool _revealed = false;
  List<AddressInfo> _addresses = [];

  // ETH
  String? _evmBalanceEth;
  bool _loadingEth = false;
  String? _ethError;

  // ERC-20
  final _erc20 = Erc20Service();
  final List<Token> _tokens = DefaultTokens.ethMainnet;
  final Map<String, String> _tokenBalances = {};
  bool _loadingTokens = false;
  String? _tokenError;

  // BTC
  bool _loadingBtc = false;
  String? _btcError;
  String? _btcBalance; // строка в BTC, например "0.00123456"
  bool _needsSetup = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final s = await SecureStore().readSeed();
    _seed = s;
    if (s == null || s.isEmpty) {
      setState(() {
        _needsSetup = true;
      });
      return;
    }
    if (s != null) {
      final evmAddr = await EvmDerivationService().deriveFirstAddress(s);
      final btcAddr = BtcDerivationService().deriveFirstBech32(s);
      _addresses = [
        AddressInfo(
            chain: 'EVM',
            address: evmAddr.hexEip55,
            derivationPath: EvmDerivationService.defaultPath),
        AddressInfo(
            chain: 'BTC',
            address: btcAddr,
            derivationPath: BtcDerivationService.defaultPath),
      ];
      await _fetchEthBalance(evmAddr.hexEip55);
      await _fetchErc20Balances(evmAddr);
      await _fetchBtcBalance(btcAddr);
    }
    if (mounted) setState(() {});
  }

  Future<void> _fetchEthBalance(String evmAddress) async {
    setState(() {
      _loadingEth = true;
      _ethError = null;
    });
    try {
      final addr = EthereumAddress.fromHex(evmAddress);
      final bal = await EvmClient().getEthBalance(addr);
      _evmBalanceEth = bal.getValueInUnit(EtherUnit.ether).toStringAsFixed(6);
    } catch (e) {
      _evmBalanceEth = null;
      _ethError = 'Failed to load ETH balance: $e';
    } finally {
      if (mounted)
        setState(() {
          _loadingEth = false;
        });
    }
  }

  Future<void> _fetchErc20Balances(EthereumAddress evmAddress) async {
    setState(() {
      _loadingTokens = true;
      _tokenError = null;
      _tokenBalances.clear();
    });
    try {
      for (final t in _tokens) {
        if (t.chainId != AppConfig.evmChainId) continue;
        try {
          final d = await _erc20.decimals(t.contract);
          final val =
              await _erc20.balance(t.contract, evmAddress, knownDecimals: d);
          _tokenBalances[t.symbol] = val.toStringAsFixed(4);
        } catch (_) {
          _tokenBalances[t.symbol] = '—';
        }
        if (mounted) setState(() {}); // прогрессивные обновления
      }
    } catch (e) {
      _tokenError = 'Failed to load tokens: $e';
    } finally {
      if (mounted)
        setState(() {
          _loadingTokens = false;
        });
    }
  }

  Future<void> _fetchBtcBalance(String btcAddress) async {
    setState(() {
      _loadingBtc = true;
      _btcError = null;
      _btcBalance = null;
    });
    try {
      final svc = BtcExplorerService();
      final sats = await svc.fetchBalanceSats(btcAddress);
      final btc = BtcExplorerService.satsToBtc(sats);
      // Покажем до 8 знаков (BTC максимум 8 знаков после запятой)
      _btcBalance = btc.toStringAsFixed(8);
    } catch (e) {
      _btcError = 'Failed to load BTC balance: $e';
    } finally {
      if (mounted) {
        setState(() {
          _loadingBtc = false;
        });
      }
    }
  }

  Widget _seedRow() {
    return Row(
      children: [
        const Text('Seed phrase: ',
            style: TextStyle(fontWeight: FontWeight.w600)),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SelectableText(
              _revealed ? (_seed ?? '—') : '•' * 12,
              maxLines: 1,
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            final ok = await AuthGate.ensureUnlocked(context);
            if (!ok) return;
            setState(() => _revealed = !_revealed);
          },
          child: Text(_revealed ? 'Hide' : 'Reveal'),
        ),
      ],
    );
  }

  Widget _evmSection(AddressInfo a) {
    final evmAddr = EthereumAddress.fromHex(a.address);
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: Text('EVM: ${a.address}'),
            subtitle: Text(a.derivationPath),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      ReceiveScreen(chain: a.chain, address: a.address)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 56, right: 8, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loadingEth)
                  const Text('Loading ETH balance...')
                else if (_ethError != null)
                  Text(_ethError!, style: const TextStyle(color: Colors.red))
                else if (_evmBalanceEth != null)
                  Text('ETH: $_evmBalanceEth'),
                TextButton(
                  onPressed: () => _fetchEthBalance(a.address),
                  child: const Text('Refresh ETH balance'),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 56, right: 8, top: 4, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Tokens',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _fetchErc20Balances(evmAddr),
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
                if (_loadingTokens)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text('Loading tokens...'),
                  ),
                if (_tokenError != null)
                  Text(_tokenError!, style: const TextStyle(color: Colors.red)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _tokens.map((t) {
                    final bal = _tokenBalances[t.symbol];
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(left: 0, right: 0),
                      leading: const Icon(Icons.token),
                      title: Text('${t.symbol}  ${bal ?? '—'}'),
                      subtitle: Text(t.name),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 56, right: 8, bottom: 8),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.north_east),
                  title: const Text('Send ETH'),
                  onTap: () async {
                    final ok = await AuthGate.ensureUnlocked(context);
                    if (!ok) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              SendEthScreen(fromAddress: a.address)),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Send Token (ERC-20)'),
                  onTap: () async {
                    final ok = await AuthGate.ensureUnlocked(context);
                    if (!ok) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              SendTokenScreen(fromAddress: a.address)),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.qr_code),
                  title: const Text('Receive'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            ReceiveScreen(chain: a.chain, address: a.address)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 12),
        ],
      ),
    );
  }

  Widget _btcSection(AddressInfo a) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: Text('BTC: ${a.address}'),
            subtitle: Text(a.derivationPath),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      ReceiveScreen(chain: a.chain, address: a.address)),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 56, right: 8, top: 4, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loadingBtc)
                  const Text('Loading BTC balance...')
                else if (_btcError != null)
                  Text(_btcError!, style: const TextStyle(color: Colors.red))
                else if (_btcBalance != null)
                  Text('BTC: $_btcBalance'),
                TextButton(
                  onPressed: () => _fetchBtcBalance(a.address),
                  child: const Text('Refresh BTC balance'),
                ),
              ],
            ),
          ),
          const Divider(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final evm = _addresses.where((a) => a.chain == 'EVM').toList();
    final btc = _addresses.where((a) => a.chain == 'BTC').toList();

    // 1) если кошелёк не создан — показываем экран с кнопкой Create/Import
    if (_needsSetup) {
      return Scaffold(
        appBar: AppBar(title: const Text('Deus Wallet')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No wallet found'),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const OnboardingWelcomeScreen()),
                  );
                },
                child: const Text('Create / Import'),
              ),
            ],
          ),
        ),
      );
    }

    // 2) обычный экран кошелька
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deus Wallet'),
        // (опционально можно вернуть экшены безопасности/вайпа, если были)
        // actions: [...],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Stage 4–8: EVM balances + send, BTC balance, PIN lock, Settings'),
            const SizedBox(height: 6),
            Text(
              'RPC: ${AppConfig.evmRpcUrl}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            const Divider(height: 24),
            _seedRow(),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final a in evm) _evmSection(a),
                  for (final a in btc) _btcSection(a),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
