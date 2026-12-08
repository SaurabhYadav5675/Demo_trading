import 'package:demo_trading/features/home/domain/usecases/get_demo_10.dart';
import 'package:demo_trading/features/home/presentation/cubit/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getDemo10) : super(const HomeLoading());

  final GetDemo10 _getDemo10;

  Future<void> getDemo10() async {
    emit(const HomeLoading());
    try {
      final stocks = await _getDemo10();
      emit(HomeLoaded(stocks));
    } catch (_) {
      emit(const HomeFailure('Could not load stocks'));
    }
  }
}
