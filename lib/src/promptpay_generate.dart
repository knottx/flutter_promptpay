import 'package:flutter_promptpay/src/promptpay_amount.dart';
import 'package:flutter_promptpay/src/promptpay_payload.dart';
import 'package:flutter_promptpay/src/promptpay_recipient.dart';

/// Generates PromptPay QR payload strings.
///
/// The payload is the text to encode in a QR code. Use it with your own QR
/// renderer, or use the `PromptPayQrView` widget instead.
abstract final class PromptPay {
  /// Returns the payload for a PromptPay credit transfer to [recipient].
  ///
  /// Without an [amount], the payer's banking app asks the payer to enter
  /// the amount and the QR code can be reused (EMVCo point of initiation
  /// `11`). With an [amount], the app pre-fills it (point of initiation
  /// `12`).
  ///
  /// ```dart
  /// final payload = PromptPay.payload(
  ///   recipient: PromptPayRecipient.mobileNumber('0812345678'),
  ///   amount: PromptPayAmount.parse('150.50'),
  /// );
  /// ```
  static String payload({
    required PromptPayRecipient recipient,
    PromptPayAmount? amount,
  }) {
    return encodePromptPayPayload(
      type: recipient.type,
      value: recipient.value,
      amount: amount,
    );
  }
}
