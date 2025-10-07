/// Temporary config for Stage 3. Later we'll fetch this from Remote Config (admin panel).
class AppConfig {
  /// Put your Ethereum RPC endpoint here.
  /// Examples:
  ///  - Ankr/Alchemy/Infura HTTPS URL
  ///  - Public RPC (not recommended for production)
  static const String evmRpcUrl = 'https://mainnet.infura.io/v3/1fe978248c85482798840c13f216e4ac';
  static const int evmChainId = 1; // Ethereum mainnet
  static const String btcExplorerBase = 'https://blockstream.info/api';

}
