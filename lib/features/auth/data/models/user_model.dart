import 'package:demo_trading/core/services/sqlite/tables/user_table.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.mobileNumber,
    required this.walletBalance,
    required this.isActive,
    this.lastName,
    this.email,
  });

  final int id;
  final String firstName;
  final String? lastName;
  final String mobileNumber;
  final String? email;
  final double walletBalance;
  final bool isActive;

  factory UserModel.fromMap(Map<String, Object?> row) {
    return UserModel(
      id: row[UserTable.id] as int? ?? 0,
      firstName: row[UserTable.firstName] as String? ?? '',
      lastName: row[UserTable.lastName] as String?,
      mobileNumber: row[UserTable.mobileNumber] as String? ?? '',
      email: row[UserTable.email] as String?,
      walletBalance: (row[UserTable.walletBalance] as num?)?.toDouble() ?? 0,
      isActive: (row[UserTable.isActive] as int? ?? 0) == 1,
    );
  }

  AppUser toEntity() {
    return AppUser(
      id: id,
      firstName: firstName,
      lastName: lastName,
      mobileNumber: mobileNumber,
      email: email,
      walletBalance: walletBalance,
      isActive: isActive,
    );
  }
}
