import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:flutter/material.dart';

class StockQuoteTile extends StatelessWidget {
  const StockQuoteTile({super.key, required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final change = stock.change;
    final changeColor = _changeColor(theme.colorScheme, change.paise);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.black.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              stock.symbol,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                stock.ltp.inr,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${change.signed}  ${change.percentOf(stock.previousClose)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: changeColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _changeColor(ColorScheme scheme, int paise) {
    if (paise > 0) {
      return const Color(0xFF14804A);
    }
    if (paise < 0) {
      return const Color(0xFFC62828);
    }
    return scheme.onSurfaceVariant;
  }
}
