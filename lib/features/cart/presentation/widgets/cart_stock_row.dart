import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_quote_card.dart';
import 'package:flutter/material.dart';

class CartStockRow extends StatelessWidget {
  const CartStockRow({super.key, required this.symbol, required this.onRemove});

  final String symbol;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final stock =
        DemoStocks.find(symbol) ??
        DemoStock(symbol: symbol, name: symbol, ltpPaise: 0);

    return WatchlistQuoteCard(
      stock: stock,
      onTap: () => BuySellTicketSheet.show(context, symbol: symbol),
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.close, size: 18),
      ),
    );
  }
}
