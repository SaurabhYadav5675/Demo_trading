import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:flutter/material.dart';

class WatchlistQuoteCard extends StatelessWidget {
  const WatchlistQuoteCard({
    super.key,
    required this.stock,
    this.onTap,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.footer,
  });

  final CatalogStock stock;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return QuoteStockCard(
      symbol: stock.symbol,
      name: stock.name,
      onTap: onTap,
      leading: leading,
      trailing: trailing,
      enabled: enabled,
      badge: footer,
    );
  }
}
