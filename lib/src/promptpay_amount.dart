/// An exact, preset payment amount in Thai baht (THB), stored as whole satang.
///
/// One baht is 100 satang. A QR code with an amount asks the payer's banking
/// app to pre-fill it; use `null` instead of an amount when the payer should
/// type the amount.
///
/// ```dart
/// PromptPayAmount.satang(15050); // 150.50 THB
/// PromptPayAmount.parse('150.50'); // 150.50 THB
/// ```
final class PromptPayAmount {
  /// Creates an amount from a whole number of [satang].
  ///
  /// Throws a [RangeError] unless `1 <= satang <= maxSatang`.
  PromptPayAmount.satang(this.satang) {
    RangeError.checkValueInInterval(satang, 1, maxSatang, 'satang');
  }

  /// Parses a baht amount written as a plain decimal string.
  ///
  /// Accepts digits with an optional `.` followed by one or two decimal
  /// digits, such as `150`, `150.5` or `150.50`. Surrounding whitespace is
  /// ignored. Signs, exponents, thousands separators and the `,` decimal
  /// separator are rejected, so the result never depends on the device
  /// locale. Values with more than two decimal places are rejected rather
  /// than rounded.
  ///
  /// Throws a [FormatException] if [baht] is not a valid amount, is zero, or
  /// is larger than 9999999999.99.
  factory PromptPayAmount.parse(String baht) {
    final result = _parse(baht);
    if (result is PromptPayAmount) return result;
    throw FormatException(result as String);
  }

  /// Like [PromptPayAmount.parse], but returns `null` instead of throwing.
  static PromptPayAmount? tryParse(String baht) {
    final result = _parse(baht);
    return result is PromptPayAmount ? result : null;
  }

  /// The largest supported amount in satang (9999999999.99 THB).
  ///
  /// EMVCo limits the transaction amount field to 13 characters.
  static const int maxSatang = 999999999999;

  /// The amount in satang. Always between 1 and [maxSatang].
  final int satang;

  static final RegExp _decimal = RegExp(r'^([0-9]+)(?:\.([0-9]{1,2}))?$');

  /// Returns a [PromptPayAmount] or an error message.
  static Object _parse(String source) {
    final match = _decimal.firstMatch(source.trim());
    if (match == null) {
      return 'An amount must be a number of baht with at most two decimal '
          'places and "." as the decimal separator, for example 150 or '
          '150.50.';
    }
    final whole = match.group(1)!.replaceFirst(RegExp('^0+'), '');
    // 10 integer digits is the most that fits the 13-character amount field.
    // Checking before int.parse also keeps the arithmetic exact on the web.
    if (whole.length > 10) {
      return 'An amount must not be larger than 9999999999.99 baht.';
    }
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    final satang =
        int.parse(whole.isEmpty ? '0' : whole) * 100 + int.parse(fraction);
    if (satang == 0) {
      return 'An amount must be greater than zero. Leave the amount out to '
          'let the payer enter it.';
    }
    return PromptPayAmount.satang(satang);
  }

  /// The amount as written in the QR payload, always with two decimals,
  /// for example `150.50`.
  @override
  String toString() {
    final baht = satang ~/ 100;
    final cents = (satang % 100).toString().padLeft(2, '0');
    return '$baht.$cents';
  }

  @override
  bool operator ==(Object other) =>
      other is PromptPayAmount && other.satang == satang;

  @override
  int get hashCode => satang.hashCode;
}
