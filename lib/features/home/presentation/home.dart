import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_state.dart';
import 'package:demo_trading/features/home/presentation/widgets/stock_quote_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F8),
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(16),
              Text(
                'Markets',
                style: AppTextStyles.size18.copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(4),
              Text(
                'Top stocks from your demo book',
                style: AppTextStyles.size12.copyWith(
                  color: Colors.black.withValues(alpha: 0.5),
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
                      HomeLoaded(:final stocks) => _StockList(stocks: stocks),
                      HomeFailure(:final message) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(message),
                            const Gap(12),
                            FilledButton(
                              onPressed: () =>
                                  context.read<HomeCubit>().getDemo10(),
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
          style: AppTextStyles.size14.copyWith(
            color: Colors.black.withValues(alpha: 0.55),
          ),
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
