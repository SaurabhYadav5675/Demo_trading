import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockQuoteTile extends StatelessWidget {
  const StockQuoteTile({super.key, required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final live = context.read<MarketFeed>().quoteOf(stock.symbol);
    if (live == null) {
      return _card(
        context: context,
        symbol: stock.symbol,
        name: stock.name,
        ltp: stock.ltp,
        change: stock.change,
        previousClose: stock.previousClose,
      );
    }
    return ValueListenableBuilder<Quote>(
      valueListenable: live,
      builder: (context, quote, _) {
        return _card(
          context: context,
          symbol: quote.symbol,
          name: quote.name,
          ltp: quote.ltp,
          change: quote.change,
          previousClose: quote.previousClose,
        );
      },
    );
  }

  Widget _card({
    required BuildContext context,
    required String symbol,
    required String name,
    required Money ltp,
    required Money change,
    required Money previousClose,
  }) {
    final changeColor = _changeColor(change.paise);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => BuySellTicketSheet.show(context, symbol: symbol),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      symbol,
                      style: AppTextStyles.size14.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Text(
                    ltp.inr,
                    style: AppTextStyles.size14.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: AppTextStyles.size12.copyWith(letterSpacing: 0.2),
                    ),
                  ),
                  Text(
                    '${change.signed}  ${change.percentOf(previousClose)}',
                    style: AppTextStyles.size12.copyWith(
                      color: changeColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _changeColor(int paise) {
    if (paise > 0) {
      return const Color(0xFF14804A);
    }
    if (paise < 0) {
      return const Color(0xFFC62828);
    }
    return Colors.black.withValues(alpha: 0.6);
  }
}
