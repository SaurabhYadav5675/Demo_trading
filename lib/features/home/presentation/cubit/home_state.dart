import 'package:demo_trading/features/home/domain/entities/stock.dart';

sealed class HomeState {
  const HomeState();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded(this.stocks);

  final List<Stock> stocks;
}

class HomeFailure extends HomeState {
  const HomeFailure(this.message);

  final String message;
}
