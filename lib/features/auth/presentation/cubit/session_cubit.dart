import 'package:demo_trading/core/services/prefs/session_prefs.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';
import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({required SessionPrefs prefs, required UserRepository users})
    : _prefs = prefs,
      _users = users,
      super(const SessionLoading());

  final SessionPrefs _prefs;
  final UserRepository _users;

  AppUser? get currentUser {
    final current = state;
    if (current is SessionAuthenticated) {
      return current.user;
    }
    return null;
  }

  Future<void> restoreSession() async {
    emit(const SessionLoading());
    final userId = _prefs.userId;
    if (userId == null || !_prefs.isLogin) {
      emit(const SessionUnauthenticated());
      return;
    }
    try {
      final user = await _users.getById(userId);
      if (user == null || !user.isActive || user.firstName.isEmpty) {
        await _prefs.clear();
        emit(const SessionUnauthenticated());
        return;
      }
      emit(SessionAuthenticated(user));
    } catch (_) {
      emit(const SessionUnauthenticated());
    }
  }

  Future<void> setLoggedIn(AppUser user) async {
    await _prefs.saveSession(userId: user.id);
    emit(SessionAuthenticated(user));
  }

  Future<void> updateProfile({
    required String firstName,
    String? lastName,
    String? email,
  }) async {
    final user = currentUser;
    if (user == null) {
      return;
    }
    final updated = await _users.updateProfile(
      id: user.id,
      firstName: firstName.trim(),
      lastName: lastName,
      email: email,
    );
    emit(SessionAuthenticated(updated));
  }

  Future<void> logout() async {
    await _prefs.clear();
    emit(const SessionUnauthenticated());
  }
}
