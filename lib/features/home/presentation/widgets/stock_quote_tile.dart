import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:flutter/material.dart';

class StockQuoteTile extends StatelessWidget {
  const StockQuoteTile({super.key, required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    return QuoteStockCard(
      symbol: stock.symbol,
      name: stock.name,
      onTap: () => BuySellTicketSheet.show(context, symbol: stock.symbol),
    );
  }
}
