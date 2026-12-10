import 'package:demo_trading/features/auth/domain/entities/app_user.dart';

abstract class UserRepository {
  Future<AppUser?> getById(int id);

  Future<AppUser?> getByMobile(String mobileNumber);

  Future<AppUser> create({
    required String firstName,
    required String mobileNumber,
    String? lastName,
    String? email,
  });

  Future<AppUser> updateProfile({
    required int id,
    required String firstName,
    String? lastName,
    String? email,
  });
}
