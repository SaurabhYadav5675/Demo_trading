class CatalogStock {
  const CatalogStock({
    required this.symbol,
    required this.name,
    required this.ltpPaise,
    this.id,
  });

  final int? id;
  final String symbol;
  final String name;
  final int ltpPaise;
}

class StockCatalog {
  StockCatalog(List<CatalogStock> stocks) {
    replace(stocks);
  }

  final Map<String, CatalogStock> _bySymbol = {};
  List<CatalogStock> _all = const [];

  List<CatalogStock> get all => _all;

  Set<String> get symbols => _bySymbol.keys.toSet();

  CatalogStock? find(String symbol) => _bySymbol[symbol];

  int? idOf(String symbol) => _bySymbol[symbol]?.id;

  void replace(List<CatalogStock> stocks) {
    _bySymbol
      ..clear()
      ..addAll({for (final stock in stocks) stock.symbol: stock});
    _all = List<CatalogStock>.unmodifiable(stocks);
  }
}
