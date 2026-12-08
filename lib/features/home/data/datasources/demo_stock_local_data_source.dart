import 'package:demo_trading/features/home/data/models/stock_model.dart';

class DemoStockLocalDataSource {
  const DemoStockLocalDataSource();

  Future<List<StockModel>> getDemo10() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return const [
      StockModel(symbol: 'RELIANCE', ltpPaise: 128550),
      StockModel(symbol: 'TCS', ltpPaise: 412000),
      StockModel(symbol: 'INFY', ltpPaise: 185625),
      StockModel(symbol: 'HDFCBANK', ltpPaise: 174280),
      StockModel(symbol: 'ICICIBANK', ltpPaise: 128840),
      StockModel(symbol: 'SBIN', ltpPaise: 82560),
      StockModel(symbol: 'ITC', ltpPaise: 46815),
      StockModel(symbol: 'LT', ltpPaise: 362500),
      StockModel(symbol: 'BHARTIARTL', ltpPaise: 164890),
      StockModel(symbol: 'AXISBANK', ltpPaise: 112435),
    ];
  }
}
