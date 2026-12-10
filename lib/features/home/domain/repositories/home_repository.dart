import 'package:demo_trading/features/home/domain/entities/stock.dart';

abstract class HomeRepository {
  Future<List<Stock>> getActiveStocks();
}
