import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/holdings/presentation/cubit/holdings_sort_cubit.dart';
import 'package:demo_trading/features/holdings/presentation/holdings_sort.dart';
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
    return BlocProvider(
      create: (context) => HoldingsSortCubit(
        trading: context.read<TradingCubit>(),
        feed: context.read<MarketFeed>(),
        catalog: context.read<StockCatalog>(),
      ),
      child: SafeArea(
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: const AppBarMaster(),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: BlocBuilder<TradingCubit, TradingState>(
              buildWhen: (previous, next) =>
                  !identical(previous.holdings, next.holdings) ||
                  previous.walletRupees != next.walletRupees,
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Gap(16),
                    PortfolioSummary(state: state),
                    const Gap(20),
                    Row(
                      children: [
                        Text(
                          'Holdings',
                          style: AppTextStyles.size18.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (state.holdings.length > 1) const _SortBar(),
                      ],
                    ),
                    const Gap(10),
                    if (state.holdings.isEmpty)
                      EmptyHoldings(wallet: state.wallet)
                    else
                      const Expanded(child: _HoldingsList()),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar();

  @override
  Widget build(BuildContext context) {
    final sort = context.select((HoldingsSortCubit cubit) => cubit.state.sort);
    return Wrap(
      spacing: 6,
      children: [
        for (final key in HoldingsSortKey.values)
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            showCheckmark: false,
            selected: sort.key == key,
            onSelected: (_) => context.read<HoldingsSortCubit>().select(key),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(key.label),
                if (sort.key == key) ...[
                  const Gap(2),
                  Icon(
                    sort.descending ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 14,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Rebuilds only when the sort order changes. Rows are keyed by symbol and
/// located via [findChildIndexCallback], so a reorder moves existing row
/// elements instead of recreating them.
class _HoldingsList extends StatelessWidget {
  const _HoldingsList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HoldingsSortCubit, HoldingsSortState>(
      builder: (context, state) {
        final holdings = state.holdings;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: holdings.length,
          findChildIndexCallback: (key) {
            final symbol = (key as ValueKey<String>).value;
            final index = holdings.indexWhere((h) => h.symbol == symbol);
            return index < 0 ? null : index;
          },
          itemBuilder: (context, index) {
            final holding = holdings[index];
            return _HoldingRow(key: ValueKey(holding.symbol), holding: holding);
          },
        );
      },
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({super.key, required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final avg = Money(holding.avgPaise).inr;
    return QuoteStockCard(
      symbol: holding.symbol,
      onTap: () => BuySellTicketSheet.show(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
      metricsBuilder: (ltp) {
        final pnl = Money(holdingPnlPaise(holding, ltp.paise));
        return [
          QuoteMetric(label: 'Qty', value: '${holding.quantity}'),
          QuoteMetric(label: 'Avg', value: avg),
          QuoteMetric(
            label: 'Value',
            value: Money(holdingValuePaise(holding, ltp.paise)).inr,
          ),
          QuoteMetric(
            label: 'P&L',
            value: pnl.signed,
            color: AppColors.forChange(pnl.paise, flat: AppColors.textPrimary),
          ),
        ];
      },
    );
  }
}
