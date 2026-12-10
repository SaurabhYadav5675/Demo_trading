import 'package:demo_trading/features/auth/data/datasources/user_local_data_source.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';
import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl(this._dataSource);

  final UserLocalDataSource _dataSource;

  @override
  Future<AppUser?> getById(int id) async {
    final model = await _dataSource.getById(id);
    return model?.toEntity();
  }

  @override
  Future<AppUser?> getByMobile(String mobileNumber) async {
    final model = await _dataSource.getByMobile(mobileNumber);
    return model?.toEntity();
  }

  @override
  Future<AppUser> create({
    required String firstName,
    required String mobileNumber,
    String? lastName,
    String? email,
  }) async {
    final model = await _dataSource.insert(
      firstName: firstName,
      mobileNumber: mobileNumber,
      lastName: lastName,
      email: email,
    );
    return model.toEntity();
  }

  @override
  Future<AppUser> updateProfile({
    required int id,
    required String firstName,
    String? lastName,
    String? email,
  }) async {
    final model = await _dataSource.updateProfile(
      id: id,
      firstName: firstName,
      lastName: lastName,
      email: email,
    );
    return model.toEntity();
  }
}
