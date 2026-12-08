import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/features/home/data/models/stock_model.dart';

class DemoStockLocalDataSource {
  const DemoStockLocalDataSource();

  Future<List<StockModel>> getDemo10() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return [
      for (final stock in DemoStocks.all)
        StockModel(
          symbol: stock.symbol,
          ltpPaise: stock.ltpPaise,
          name: stock.name,
        ),
    ];
  }
}
