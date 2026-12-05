import 'package:flutter_promptpay/src/promptpay_account_type.dart';

/// A validated PromptPay ID that receives the payment.
///
/// Create one with [PromptPayRecipient.mobileNumber],
/// [PromptPayRecipient.nationalId] or [PromptPayRecipient.eWalletId]. Each
/// constructor checks the format and throws a [FormatException] when the
/// input cannot be a valid ID. Exception messages never contain the input,
/// so they are safe to log or show to the user.
///
/// Validation only checks the format. Whether the ID is registered with
/// PromptPay is checked by the payer's banking app, which shows the
/// registered name before the payer confirms.
final class PromptPayRecipient {
  const PromptPayRecipient._(this.type, this.value);

  /// Creates a recipient of the given [type] from [id], using the matching
  /// constructor below.
  ///
  /// Throws a [FormatException] if [id] is not valid for [type].
  factory PromptPayRecipient(PromptPayAccountType type, String id) {
    return switch (type) {
      PromptPayAccountType.mobileNumber => PromptPayRecipient.mobileNumber(id),
      PromptPayAccountType.nationalId => PromptPayRecipient.nationalId(id),
      PromptPayAccountType.eWalletId => PromptPayRecipient.eWalletId(id),
    };
  }

  /// A Thai mobile number registered with PromptPay.
  ///
  /// Accepts the local form, 10 digits starting with `0` (`0812345678`), or
  /// the international form, `+66` or `66` followed by the 9 digits after the
  /// leading `0` (`+66812345678`). The 13-digit payload form `0066812345678`
  /// is accepted as well. Spaces, hyphens, dots and parentheses are ignored.
  ///
  /// All forms are stored as `0066` followed by the 9 digits, as the Thai QR
  /// Code Payment Standard requires. No other rewriting is done: a `0` after
  /// the country code, as in `+66 081 234 5678`, is rejected instead of
  /// being guessed away.
  factory PromptPayRecipient.mobileNumber(String mobileNumber) {
    var input = mobileNumber.trim();
    final international = input.startsWith('+');
    if (international) input = input.substring(1);
    final digits = input.replaceAll(_phoneSeparators, '');
    if (!_digitsOnly.hasMatch(digits)) {
      throw const FormatException(
        'A mobile number may only contain digits, spaces, hyphens, dots, '
        'parentheses and a leading "+".',
      );
    }

    final String? subscriber;
    if (international) {
      subscriber = digits.length == 11 && digits.startsWith('66')
          ? digits.substring(2)
          : null;
    } else if (digits.length == 10 && digits.startsWith('0')) {
      subscriber = digits.substring(1);
    } else if (digits.length == 11 && digits.startsWith('66')) {
      subscriber = digits.substring(2);
    } else if (digits.length == 13 && digits.startsWith('0066')) {
      subscriber = digits.substring(4);
    } else {
      subscriber = null;
    }

    if (subscriber == null) {
      throw const FormatException(
        'A Thai mobile number must be 10 digits starting with 0, such as '
        '081 234 5678, or +66 followed by the 9 digits after the 0, such as '
        '+66 81 234 5678.',
      );
    }
    return PromptPayRecipient._(
      PromptPayAccountType.mobileNumber,
      '0066$subscriber',
    );
  }

  /// A 13-digit Thai national ID or tax ID registered with PromptPay.
  ///
  /// Spaces and hyphens are ignored, so `1-2345-67890-12-1` is accepted. The
  /// last digit must be the check digit of the first 12 digits.
  factory PromptPayRecipient.nationalId(String nationalId) {
    final digits = nationalId.replaceAll(_idSeparators, '');
    if (digits.length != 13 || !_digitsOnly.hasMatch(digits)) {
      throw const FormatException(
        'A national ID or tax ID must be 13 digits.',
      );
    }
    if (!_hasValidCheckDigit(digits)) {
      throw const FormatException(
        'The last digit of the national ID or tax ID does not match its '
        'check digit. Check the ID for a typo.',
      );
    }
    return PromptPayRecipient._(PromptPayAccountType.nationalId, digits);
  }

  /// A 15-digit e-wallet ID registered with PromptPay.
  ///
  /// Spaces and hyphens are ignored.
  factory PromptPayRecipient.eWalletId(String eWalletId) {
    final digits = eWalletId.replaceAll(_idSeparators, '');
    if (digits.length != 15 || !_digitsOnly.hasMatch(digits)) {
      throw const FormatException('An e-wallet ID must be 15 digits.');
    }
    return PromptPayRecipient._(PromptPayAccountType.eWalletId, digits);
  }

  /// The kind of PromptPay ID.
  final PromptPayAccountType type;

  /// The normalized digits written into the payload, for example
  /// `0066812345678` for the mobile number `081-234-5678`.
  final String value;

  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
  static final RegExp _phoneSeparators = RegExp(r'[\s\-.()]');
  static final RegExp _idSeparators = RegExp(r'[\s\-]');

  /// Thai national ID and tax ID check digit: the weighted sum of the first
  /// 12 digits (weights 13 down to 2), as `(11 - sum % 11) % 10`.
  static bool _hasValidCheckDigit(String digits) {
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      sum += (digits.codeUnitAt(i) - 0x30) * (13 - i);
    }
    return (11 - sum % 11) % 10 == digits.codeUnitAt(12) - 0x30;
  }

  @override
  bool operator ==(Object other) =>
      other is PromptPayRecipient && other.type == type && other.value == value;

  @override
  int get hashCode => Object.hash(type, value);

  /// Describes the recipient with all but the last four digits masked, so
  /// the ID does not end up in logs.
  @override
  String toString() {
    final visible = value.substring(value.length - 4);
    return 'PromptPayRecipient(${type.name}, '
        '${'*' * (value.length - 4)}$visible)';
  }
}
