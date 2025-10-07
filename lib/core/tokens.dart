// Default ERC-20 tokens for Ethereum mainnet (chainId = 1)
import '../models/token.dart';

class DefaultTokens {
  static const List<Token> ethMainnet = [
    Token(
      symbol: 'USDC',
      name: 'USD Coin',
      // Circle USDC (proxy)
      contract: '0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48',
      chainId: 1,
    ),
    Token(
      symbol: 'USDT',
      name: 'Tether USD',
      contract: '0xdAC17F958D2ee523a2206206994597C13D831ec7',
      chainId: 1,
    ),
    Token(
      symbol: 'WETH',
      name: 'Wrapped Ether',
      contract: '0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2',
      chainId: 1,
    ),
  ];
}
