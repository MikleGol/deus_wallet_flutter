class Token {
  final String symbol;
  final String name;
  final String contract; // checksummed 0x...
  final int chainId;     // 1 = Ethereum mainnet
  final int? decimals;   // optional cache

  const Token({
    required this.symbol,
    required this.name,
    required this.contract,
    required this.chainId,
    this.decimals,
  });

  Token copyWith({int? decimals}) => Token(
    symbol: symbol,
    name: name,
    contract: contract,
    chainId: chainId,
    decimals: decimals ?? this.decimals,
  );
}
