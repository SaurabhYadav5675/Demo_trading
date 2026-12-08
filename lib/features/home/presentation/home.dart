import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_cubit.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_state.dart';
import 'package:demo_trading/features/home/presentation/widgets/stock_quote_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().getDemo10();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(14),
              Text(
                'Top 10 stocks',
                style: AppTextStyles.size18.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) {
                      return switch (state) {
                        HomeLoading() => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        HomeLoaded(:final stocks) => _StockList(stocks: stocks),
                        HomeFailure(:final message) => Center(
                          child: Text(message),
                        ),
                      };
                    },
                  ),
                ),
              ),
              const Gap(10),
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
    return ListView.builder(
      itemCount: stocks.length,
      itemBuilder: (context, index) {
        final stock = stocks[index];
        return StockQuoteTile(key: ValueKey(stock.symbol), stock: stock);
      },
    );
  }
}
