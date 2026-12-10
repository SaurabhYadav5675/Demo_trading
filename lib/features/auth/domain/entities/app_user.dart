class AppUser {
  const AppUser({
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

  String get displayName {
    final last = lastName?.trim();
    if (last == null || last.isEmpty) {
      return firstName;
    }
    return '$firstName $last';
  }

  String get initials {
    final first = firstName.trim();
    final last = lastName?.trim() ?? '';
    final a = first.isNotEmpty ? first[0] : '';
    final b = last.isNotEmpty ? last[0] : (first.length > 1 ? first[1] : '');
    return '$a$b'.toUpperCase();
  }

  AppUser copyWith({
    String? firstName,
    String? lastName,
    String? email,
    double? walletBalance,
  }) {
    return AppUser(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      mobileNumber: mobileNumber,
      email: email ?? this.email,
      walletBalance: walletBalance ?? this.walletBalance,
      isActive: isActive,
    );
  }
}
