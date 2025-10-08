import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      setState(() => _needsSetup = true);
      return;
    }
    final evmAddr = await EvmDerivationService().deriveFirstAddress(s);
    final btcAddr = BtcDerivationService().deriveFirstBech32(s);
    _addresses = [
      AddressInfo(
        chain: 'EVM',
        address: evmAddr.hexEip55,
        derivationPath: EvmDerivationService.defaultPath,
      ),
      AddressInfo(
        chain: 'BTC',
        address: btcAddr,
        derivationPath: BtcDerivationService.defaultPath,
      ),
    ];
    await _refreshAll();
    if (mounted) setState(() {});
  }

  Future<void> _refreshAll() async {
    final evm = _addresses.firstWhere(
          (a) => a.chain == 'EVM',
      orElse: () => AddressInfo(chain: 'EVM', address: '', derivationPath: ''),
    );
    final btc = _addresses.firstWhere(
          (a) => a.chain == 'BTC',
      orElse: () => AddressInfo(chain: 'BTC', address: '', derivationPath: ''),
    );

    if (evm.address.isNotEmpty) {
      await _fetchEthBalance(evm.address);
      await _fetchErc20Balances(EthereumAddress.fromHex(evm.address));
    }
    if (btc.address.isNotEmpty) {
      await _fetchBtcBalance(btc.address);
    }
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
      if (mounted) setState(() => _loadingEth = false);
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
          final val = await _erc20.balance(t.contract, evmAddress, knownDecimals: d);
          _tokenBalances[t.symbol] = val.toStringAsFixed(4);
        } catch (_) {
          _tokenBalances[t.symbol] = '—';
        }
        if (mounted) setState(() {}); // прогрессивное обновление списка
      }
    } catch (e) {
      _tokenError = 'Failed to load tokens: $e';
    } finally {
      if (mounted) setState(() => _loadingTokens = false);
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
      _btcBalance = btc.toStringAsFixed(8);
    } catch (e) {
      _btcError = 'Failed to load BTC balance: $e';
    } finally {
      if (mounted) setState(() => _loadingBtc = false);
    }
  }

  // ===== UI helpers =====

  void _copyToClipboard(String value, {String label = 'Copied'}) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label)));
  }

  Widget _headerPill({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
    bool loading = false,
    String? error,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // было 64
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary.withOpacity(0.12),
                theme.colorScheme.primaryContainer.withOpacity(0.18),
              ],
            ),
            border: Border.all(color: theme.colorScheme.primary.withOpacity(0.08)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // было all(12)
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 14, // было 16
                backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                child: Icon(icon, size: 14, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.labelSmall),
                    const SizedBox(height: 2), // было 4
                    if (loading)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Text(
                        (error != null) ? '—' : value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _tinyIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      padding: EdgeInsets.zero,
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      constraints: const BoxConstraints.tightFor(width: 28, height: 28), // было 32x32
    );
  }



  Widget _refreshPill({required VoidCallback onPressed}) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          // такая же высота, как у _headerPill
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary.withOpacity(0.0),
                theme.colorScheme.primaryContainer.withOpacity(0.0),
              ],
            ),
            border: Border.all(color: theme.colorScheme.primary.withOpacity(0.0)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Center(
            child: FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
              // компактная высота, чтобы вся капсула осталась 56px
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }



  Widget _sectionCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: padding, child: child),
    );
  }

  Widget _seedSection() {
    final theme = Theme.of(context);
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.key_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              const Text('Seed phrase', style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  final ok = await AuthGate.ensureUnlocked(context);
                  if (!ok) return;
                  setState(() => _revealed = !_revealed);
                },
                child: Text(_revealed ? 'Hide' : 'Reveal'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      _revealed ? (_seed ?? '—') : '• ' * 12,
                      maxLines: 1,
                      style: const TextStyle(letterSpacing: 0.2),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy',
                  onPressed: _revealed && (_seed?.isNotEmpty ?? false)
                      ? () => _copyToClipboard(_seed!, label: 'Seed copied')
                      : null,
                  icon: const Icon(Icons.copy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Never share this phrase. Anyone with it can access your funds.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _evmSection(AddressInfo a) {
    final evmAddr = EthereumAddress.fromHex(a.address);

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(child: Text('Ξ')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EVM / Ethereum', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(a.address, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(a.derivationPath, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy address',
                onPressed: () => _copyToClipboard(a.address, label: 'Address copied'),
                icon: const Icon(Icons.copy_rounded),
              ),
              IconButton(
                tooltip: 'Receive',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReceiveScreen(chain: a.chain, address: a.address)),
                ),
                icon: const Icon(Icons.qr_code_2_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Balances quick row
          Row(
            children: [
              _headerPill(
                title: 'ETH balance',
                value: _evmBalanceEth ?? '—',
                icon: Icons.currency_bitcoin, // условно
                loading: _loadingEth,
                error: _ethError,
                onTap: () => _fetchEthBalance(a.address),
              ),
              const SizedBox(width: 12),
              _headerPill(
                title: 'Tokens',
                value: _loadingTokens
                    ? 'Loading...'
                    : (_tokenError != null ? '—' : '${_tokenBalances.length}'),
                icon: Icons.token_rounded,
                loading: _loadingTokens,
                error: _tokenError,
                onTap: () => _fetchErc20Balances(evmAddr),
              ),
            ],
          ),

          const SizedBox(height: 16),
          // Tokens list
          if (_tokenError != null)
            Text(_tokenError!, style: const TextStyle(color: Colors.red))
          else
            Column(
              children: _tokens.map((t) {
                if (t.chainId != AppConfig.evmChainId) return const SizedBox.shrink();
                final bal = _tokenBalances[t.symbol];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.blur_circular_rounded),
                  title: Text(t.symbol, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(t.name),
                  trailing: Text(bal ?? '—'),
                );
              }).toList(),
            ),

          const SizedBox(height: 8),
          // Actions row
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final ok = await AuthGate.ensureUnlocked(context);
                    if (!ok) return;
                    Navigator.push(context, MaterialPageRoute(builder: (_) => SendEthScreen(fromAddress: a.address)));
                  },
                  icon: const Icon(Icons.north_east_rounded),
                  label: const Text('Send ETH'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await AuthGate.ensureUnlocked(context);
                    if (!ok) return;
                    Navigator.push(context, MaterialPageRoute(builder: (_) => SendTokenScreen(fromAddress: a.address)));
                  },
                  icon: const Icon(Icons.currency_exchange_rounded),
                  label: const Text('Send Token'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btcSection(AddressInfo a) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(child: Text('₿')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bitcoin', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(a.address, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(a.derivationPath, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy address',
                onPressed: () => _copyToClipboard(a.address, label: 'Address copied'),
                icon: const Icon(Icons.copy_rounded),
              ),
              IconButton(
                tooltip: 'Receive',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReceiveScreen(chain: a.chain, address: a.address)),
                ),
                icon: const Icon(Icons.qr_code_2_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Balance pill
          Row(
            children: [
              _headerPill(
                title: 'BTC balance',
                value: _btcBalance ?? '—',
                icon: Icons.account_balance_wallet_rounded,
                loading: _loadingBtc,
                error: _btcError,
                onTap: () => _fetchBtcBalance(a.address),
              ),
              const SizedBox(width: 12),
              _refreshPill(
                onPressed: () => _fetchBtcBalance(a.address),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final evm = _addresses.where((a) => a.chain == 'EVM').toList();
    final btc = _addresses.where((a) => a.chain == 'BTC').toList();

    // когда кошелёк не создан — мягкий экран с CTA
    if (_needsSetup) {
      return Scaffold(
        appBar: AppBar(title: const Text('Deus Wallet')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wallet_outlined, size: 72),
              const SizedBox(height: 12),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deus Wallet'),
        actions: [
          IconButton(
            tooltip: 'Refresh all',
            onPressed: _refreshAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Lock now',
            onPressed: () {
              appsec.LockState().lockNow();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Locked')));
            },
            icon: const Icon(Icons.lock_rounded),
          ),
          IconButton(
            tooltip: 'Set PIN',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SetPinScreen())),
            icon: const Icon(Icons.pin_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        edgeOffset: 8,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Header quick balances (if present)
            if (_evmBalanceEth != null || _btcBalance != null)
              Row(
                children: [
                  _headerPill(
                    title: 'ETH',
                    value: _evmBalanceEth ?? '—',
                    icon: Icons.currency_bitcoin, // условно
                    loading: _loadingEth,
                    error: _ethError,
                    onTap: () {
                      final evmItem = evm.isNotEmpty ? evm.first : null;
                      if (evmItem != null) _fetchEthBalance(evmItem.address);
                    },
                  ),
                  const SizedBox(width: 12),
                  _headerPill(
                    title: 'BTC',
                    value: _btcBalance ?? '—',
                    icon: Icons.account_balance_wallet_rounded,
                    loading: _loadingBtc,
                    error: _btcError,
                    onTap: () {
                      final btcItem = btc.isNotEmpty ? btc.first : null;
                      if (btcItem != null) _fetchBtcBalance(btcItem.address);
                    },
                  ),
                ],
              ),

            const SizedBox(height: 16),
            _seedSection(),
            const SizedBox(height: 16),

            // EVM & BTC sections
            for (final a in evm) ...[
              _evmSection(a),
              const SizedBox(height: 16),
            ],
            for (final a in btc) ...[
              _btcSection(a),
              const SizedBox(height: 16),
            ],

            // footer (optional info)
            Center(
              child: Text(
                'RPC: ${AppConfig.evmRpcUrl}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            )
          ],
        ),
      ),
    );
  }
}
