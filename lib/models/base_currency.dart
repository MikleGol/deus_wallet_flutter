class BaseCurrency {
  final String code;   // 'USD'
  final String symbol; // '$'
  const BaseCurrency(this.code, this.symbol);
}

class BaseCurrencies {
  static const list = <BaseCurrency>[
    BaseCurrency('USD', '\$'),
    BaseCurrency('EUR', '€'),
    BaseCurrency('UAH', '₴'),
    BaseCurrency('GBP', '£'),
    BaseCurrency('PLN', 'zł'),
  ];

  static BaseCurrency byCode(String code) =>
      list.firstWhere((e) => e.code == code, orElse: () => list.first);
}
