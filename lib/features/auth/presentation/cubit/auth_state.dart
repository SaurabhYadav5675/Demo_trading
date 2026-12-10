import 'package:demo_trading/features/auth/domain/entities/app_user.dart';

enum AuthStep { number, loading, loginOtp, signUp }

class AuthFlowState {
  const AuthFlowState({
    this.step = AuthStep.number,
    this.mobile = '',
    this.error,
    this.authenticatedUser,
  });

  static const demoOtp = '1234';

  final AuthStep step;
  final String mobile;
  final String? error;
  final AppUser? authenticatedUser;

  bool get canGetOtp => mobile.length == 10;

  AuthFlowState copyWith({
    AuthStep? step,
    String? mobile,
    String? error,
    AppUser? authenticatedUser,
    bool clearError = false,
  }) {
    return AuthFlowState(
      step: step ?? this.step,
      mobile: mobile ?? this.mobile,
      error: clearError ? null : error ?? this.error,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
    );
  }
}
