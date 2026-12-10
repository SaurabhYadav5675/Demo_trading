import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';

class StockModel {
  const StockModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.pricePaise,
  });

  final int id;
  final String symbol;
  final String name;
  final int pricePaise;

  factory StockModel.fromMap(Map<String, Object?> row) {
    return StockModel(
      id: row[StockTable.id] as int? ?? 0,
      symbol: row[StockTable.symbol] as String? ?? '',
      name: row[StockTable.companyName] as String? ?? '',
      pricePaise: row[StockTable.currentPricePaise] as int? ?? 0,
    );
  }

  bool get isValid => id > 0 && symbol.isNotEmpty;

  Stock toEntity() {
    return Stock(
      id: id,
      symbol: symbol,
      name: name,
      openingPrice: Money(pricePaise),
    );
  }

  CatalogStock toCatalog() {
    return CatalogStock(
      id: id,
      symbol: symbol,
      name: name,
      ltpPaise: pricePaise,
    );
  }
}
