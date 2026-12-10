import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/holdings/presentation/portfolio_summary.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'empty_holdings.dart';

class Holdings extends StatelessWidget {
  const Holdings({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F8),
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: AnimatedBuilder(
            animation: Listenable.merge(
              context
                  .read<StockCatalog>()
                  .all
                  .map(
                    (stock) => context.read<MarketFeed>().quoteOf(stock.symbol),
                  )
                  .whereType<ValueNotifier<Quote>>()
                  .toList(),
            ),
            builder: (context, _) {
              return BlocBuilder<TradingCubit, TradingState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Gap(16),
                      Text(
                        'Portfolio',
                        style: AppTextStyles.size20.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(8),
                      PortfolioSummary(state: state),
                      const Gap(20),
                      Text(
                        'Holdings',
                        style: AppTextStyles.size18.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(10),
                      if (state.holdings.isEmpty) ...[
                        EmptyHoldings(wallet: state.wallet),
                      ] else ...[
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: state.holdings.length,
                            itemBuilder: (context, index) {
                              return _HoldingRow(
                                holding: state.holdings[index],
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final live = context.read<MarketFeed>().quoteOf(holding.symbol);
    final ltpPaise =
        live?.value.ltp.paise ??
        context.read<StockCatalog>().find(holding.symbol)?.ltpPaise ??
        holding.avgPaise;
    final value = Money(holding.quantity * ltpPaise);
    final invested = Money(holding.totalInvestmentPaise);
    final pnl = value - invested;
    final pnlColor = pnl.paise > 0
        ? const Color(0xFF14804A)
        : pnl.paise < 0
        ? const Color(0xFFC62828)
        : Colors.black;

    return QuoteStockCard(
      symbol: holding.symbol,
      onTap: () => BuySellTicketSheet.show(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
      metrics: [
        QuoteMetric(label: 'Qty', value: '${holding.quantity}'),
        QuoteMetric(label: 'Avg', value: Money(holding.avgPaise).inr),
        QuoteMetric(label: 'P&L', value: pnl.signed, color: pnlColor),
      ],
    );
  }
}
