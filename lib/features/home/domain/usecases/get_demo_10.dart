import 'package:demo_trading/features/home/domain/entities/stock.dart';
import 'package:demo_trading/features/home/domain/repositories/home_repository.dart';

class GetDemo10 {
  const GetDemo10(this._repository);

  final HomeRepository _repository;

  Future<List<Stock>> call() => _repository.getDemo10();
}
