import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_quote_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Holdings extends StatelessWidget {
  const Holdings({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BlocBuilder<TradingCubit, TradingState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(14),
                  Text(
                    'Holdings',
                    style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'Balance ${state.wallet.inr}',
                    style: AppTextStyles.size14.copyWith(
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: state.holdings.isEmpty
                        ? Center(
                            child: Text(
                              'Your holdings are empty.',
                              style: AppTextStyles.size16.copyWith(
                                color: Colors.black.withValues(alpha: 0.6),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.holdings.length,
                            itemBuilder: (context, index) {
                              final holding = state.holdings[index];
                              return _HoldingRow(holding: holding);
                            },
                          ),
                  ),
                ],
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
    final stock =
        DemoStocks.find(holding.symbol) ??
        DemoStock(
          symbol: holding.symbol,
          name: holding.symbol,
          ltpPaise: holding.avgPaise,
        );

    return WatchlistQuoteCard(
      stock: stock,
      footer: 'Qty ${holding.quantity}  ·  Avg ${Money(holding.avgPaise).inr}',
      onTap: () => BuySellTicketSheet.show(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
    );
  }
}
