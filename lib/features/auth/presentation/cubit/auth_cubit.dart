import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthFlowState> {
  AuthCubit(this._users) : super(const AuthFlowState());

  final UserRepository _users;

  void updateMobile(String value) {
    emit(
      state.copyWith(mobile: value, step: AuthStep.number, clearError: true),
    );
  }

  void editNumber() {
    emit(AuthFlowState(mobile: state.mobile, step: AuthStep.number));
  }

  Future<void> submitNumber() async {
    final mobile = state.mobile.trim();
    if (mobile.length != 10) {
      emit(state.copyWith(error: 'Enter a valid 10-digit number'));
      return;
    }
    emit(state.copyWith(step: AuthStep.loading, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 800));
    try {
      final user = await _users.getByMobile(mobile);
      if (isClosed) {
        return;
      }
      if (user != null && user.isActive) {
        emit(state.copyWith(step: AuthStep.loginOtp, clearError: true));
        return;
      }
      emit(state.copyWith(step: AuthStep.signUp, clearError: true));
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          step: AuthStep.number,
          error: 'Could not check this number',
        ),
      );
    }
  }

  Future<void> verifyLoginOtp(String otp) async {
    if (otp.length != 4) {
      emit(state.copyWith(error: 'Please enter 4 digit otp'));
      return;
    }
    if (otp != AuthFlowState.demoOtp) {
      emit(state.copyWith(error: 'Invalid OTP'));
      return;
    }
    final user = await _users.getByMobile(state.mobile);
    if (user == null) {
      emit(state.copyWith(step: AuthStep.signUp, clearError: true));
      return;
    }
    emit(state.copyWith(authenticatedUser: user, clearError: true));
  }

  Future<void> signUp({
    required String firstName,
    required String otp,
    String? lastName,
    String? email,
  }) async {
    if (firstName.trim().isEmpty) {
      emit(state.copyWith(error: 'Enter your first name'));
      return;
    }
    if (otp.length != 4) {
      emit(state.copyWith(error: 'Please enter 4 digit otp'));
      return;
    }
    if (otp != AuthFlowState.demoOtp) {
      emit(state.copyWith(error: 'Invalid OTP'));
      return;
    }
    try {
      final user = await _users.create(
        firstName: firstName.trim(),
        lastName: _optional(lastName),
        email: _optional(email),
        mobileNumber: state.mobile,
      );
      emit(state.copyWith(authenticatedUser: user, clearError: true));
    } catch (_) {
      emit(state.copyWith(error: 'Could not create account'));
    }
  }

  String? _optional(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
