import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/services/sqlite/tables/user_table.dart';
import 'package:demo_trading/features/auth/data/models/user_model.dart';

class UserLocalDataSource {
  const UserLocalDataSource(this._sqlite);

  final SqliteService _sqlite;

  Future<UserModel?> getById(int id) async {
    final rows = await _sqlite.database.query(
      UserTable.name,
      where: '${UserTable.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> getByMobile(String mobileNumber) async {
    final rows = await _sqlite.database.query(
      UserTable.name,
      where: '${UserTable.mobileNumber} = ?',
      whereArgs: [mobileNumber],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel> insert({
    required String firstName,
    required String mobileNumber,
    String? lastName,
    String? email,
  }) async {
    final id = await _sqlite.database.insert(UserTable.name, {
      UserTable.firstName: firstName,
      UserTable.lastName: lastName,
      UserTable.mobileNumber: mobileNumber,
      UserTable.email: email,
      UserTable.walletBalance: 50000,
      UserTable.isActive: 1,
    });
    final created = await getById(id);
    return created!;
  }

  Future<UserModel> updateProfile({
    required int id,
    required String firstName,
    String? lastName,
    String? email,
  }) async {
    await _sqlite.database.update(
      UserTable.name,
      {
        UserTable.firstName: firstName,
        UserTable.lastName: lastName,
        UserTable.email: email,
        UserTable.updatedAt: DateTime.now().toIso8601String(),
      },
      where: '${UserTable.id} = ?',
      whereArgs: [id],
    );
    final updated = await getById(id);
    return updated!;
  }
}
