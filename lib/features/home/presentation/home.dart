import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_state.dart';
import 'package:demo_trading/features/home/presentation/widgets/stock_quote_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Tab body for the dashboard. The dashboard owns the Scaffold and bottom nav.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    const appBar = AppBarMaster();
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox.fromSize(size: appBar.preferredSize, child: appBar),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(16),
                  Text(
                    'Markets',
                    style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'Top stocks from your demo book',
                    style: AppTextStyles.size12.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Gap(14),
                  Expanded(
                    child: BlocBuilder<HomeCubit, HomeState>(
                      builder: (context, state) {
                        return switch (state) {
                          HomeLoading() => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          HomeLoaded(:final stocks) => _StockList(
                            stocks: stocks,
                          ),
                          HomeFailure(:final message) => Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(message),
                                const Gap(12),
                                FilledButton(
                                  onPressed: () =>
                                      context.read<HomeCubit>().loadStocks(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        };
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockList extends StatelessWidget {
  const _StockList({required this.stocks});

  final List<Stock> stocks;

  @override
  Widget build(BuildContext context) {
    if (stocks.isEmpty) {
      return Center(
        child: Text(
          'No stocks in the book yet',
          style: AppTextStyles.size14.copyWith(color: AppColors.textMuted),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: stocks.length,
      itemBuilder: (context, index) {
        final stock = stocks[index];
        return StockQuoteTile(key: ValueKey(stock.symbol), stock: stock);
      },
    );
  }
}
