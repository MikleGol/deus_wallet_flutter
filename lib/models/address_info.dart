class AddressInfo {
  final String chain; // 'EVM', 'BTC', 'SOL'
  final String address;
  final String derivationPath;
  AddressInfo({required this.chain, required this.address, required this.derivationPath});
}
