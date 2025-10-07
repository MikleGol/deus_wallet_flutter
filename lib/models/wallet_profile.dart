class WalletProfile {
  final String name;
  final DateTime createdAt;
  // In Stage 2 we will add: accounts per chain, paths, public keys, addresses, etc.

  WalletProfile({
    required this.name,
    required this.createdAt,
  });
}
