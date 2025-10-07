import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';

class BtcExplorerService {
  final String base;
  const BtcExplorerService({this.base = AppConfig.btcExplorerBase});

  /// Возвращает баланс в сатоши (sats). confirmed + unconfirmed (если нужно — можно убрать unconfirmed).
  Future<BigInt> fetchBalanceSats(String address) async {
    final url = Uri.parse('$base/address/$address');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final data = json.decode(res.body) as Map<String, dynamic>;
    final chainStats = data['chain_stats'] as Map<String, dynamic>? ?? {};
    final mempoolStats = data['mempool_stats'] as Map<String, dynamic>? ?? {};

    final confirmed = BigInt.from(chainStats['funded_txo_sum'] ?? 0) - BigInt.from(chainStats['spent_txo_sum'] ?? 0);
    final unconfirmed = BigInt.from(mempoolStats['funded_txo_sum'] ?? 0) - BigInt.from(mempoolStats['spent_txo_sum'] ?? 0);

    // Если хочешь показывать только подтверждённый — верни confirmed.
    return confirmed + unconfirmed;
  }

  static double satsToBtc(BigInt sats) {
    // 1 BTC = 100_000_000 sats
    return sats.toDouble() / 100000000.0;
  }
}
