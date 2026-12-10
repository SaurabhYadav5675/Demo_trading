import 'package:demo_trading/features/auth/domain/entities/app_user.dart';

sealed class SessionState {
  const SessionState();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);

  final AppUser user;
}

class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}
