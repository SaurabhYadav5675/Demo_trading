/// Rupee amount stored as integer paise (₹1 = 100 paise).
class Money {
  const Money(this.paise);

  /// Wallet / rupee amounts stored as REAL in SQLite. Ticks stay in paise.
  factory Money.fromRupees(num rupees) => Money((rupees * 100).round());

  final int paise;

  double get rupees => paise / 100.0;

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator -(Money other) => Money(paise - other.paise);

  /// Quantity × LTP in paise. [qty] must be a non-negative integer.
  Money timesQty(int qty) => Money(paise * qty);

  /// Round-half-up integer division for average-cost math.
  static int divideHalfUp(int numerator, int denominator) {
    if (denominator == 0) {
      return 0;
    }
    final negative = (numerator < 0) != (denominator < 0);
    final n = numerator.abs();
    final d = denominator.abs();
    final result = (n + d ~/ 2) ~/ d;
    return negative ? -result : result;
  }

  /// ₹1,285.50
  String get inr {
    final sign = paise < 0 ? '-' : '';
    final parts = _parts(paise.abs());
    return '$sign₹${parts.whole}.${parts.fraction}';
  }

  /// +12.40, -3.10, or 0.00
  String get signed {
    final sign = paise > 0 ? '+' : (paise < 0 ? '-' : '');
    final parts = _parts(paise.abs());
    return '$sign${parts.whole}.${parts.fraction}';
  }

  /// Change as a percent of [base], rounded half-up to two decimals.
  String percentOf(Money base) {
    if (base.paise == 0) {
      return '0.00%';
    }
    final numerator = paise * 10000;
    final half = base.paise.abs() ~/ 2;
    final basisPoints = numerator >= 0
        ? (numerator + half) ~/ base.paise.abs()
        : (numerator - half) ~/ base.paise.abs();
    final sign = basisPoints > 0 ? '+' : (basisPoints < 0 ? '-' : '');
    final parts = _parts(basisPoints.abs());
    return '$sign${parts.whole}.${parts.fraction}%';
  }

  static _MoneyParts _parts(int absolute) {
    final whole = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    return _MoneyParts(_group(whole), fraction);
  }

  static String _group(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

class _MoneyParts {
  const _MoneyParts(this.whole, this.fraction);

  final String whole;
  final String fraction;
}
