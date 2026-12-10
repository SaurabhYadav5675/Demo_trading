import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:flutter/material.dart';

class WatchlistStockRow extends StatelessWidget {
  const WatchlistStockRow({
    super.key,
    required this.index,
    required this.symbol,
    required this.onRemove,
  });

  final int index;
  final String symbol;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return QuoteStockCard(
      symbol: symbol,
      onTap: () => BuySellTicketSheet.show(context, symbol: symbol),
      leading: ReorderableDragStartListener(
        index: index,
        child: const Padding(
          padding: EdgeInsets.only(right: 4),
          child: Icon(Icons.drag_indicator, color: Color(0xFF9AA3AB)),
        ),
      ),
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.close, size: 18),
      ),
    );
  }
}
