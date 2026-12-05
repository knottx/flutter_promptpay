// Pure Dart PromptPay payload encoder. Not exported; the public entry point
// is `PromptPay.payload`.
//
// References:
// - Bank of Thailand, "Standardized Thai QR Code for Payment Transactions"
//   (Policy Guideline, 17 April 2019), Attachment 1: Thai QR Code Payment
//   Standard, tag 29.
// - EMVCo, "EMV QR Code Specification for Payment Systems: Merchant-Presented
//   Mode", sections 3.2 and 4.

import 'dart:convert';

import 'package:flutter_promptpay/src/promptpay_account_type.dart';
import 'package:flutter_promptpay/src/promptpay_amount.dart';

/// PromptPay application ID for merchant-presented QR codes (tag 29, `00`).
const String promptPayApplicationId = 'A000000677010111';

/// Builds the payload for a PromptPay credit transfer QR code.
///
/// [value] must already be validated and normalized for [type]. Fields are
/// written in the same order as version 0.0.1 and the widely used
/// promptpay-qr reference implementation: `00 01 29 58 53 [54] 63`.
String encodePromptPayPayload({
  required PromptPayAccountType type,
  required String value,
  PromptPayAmount? amount,
}) {
  final data = StringBuffer()
    // Payload Format Indicator: "01".
    ..write(_field('00', '01'))
    // Point of Initiation Method: "11" (static) is shown for many payments,
    // "12" (dynamic) for one payment.
    ..write(_field('01', amount == null ? '11' : '12'))
    // Merchant Account Information: PromptPay credit transfer.
    ..write(
      _field(
        '29',
        _field('00', promptPayApplicationId) + _field(type.id, value),
      ),
    )
    // Country Code: Thailand.
    ..write(_field('58', 'TH'))
    // Transaction Currency: ISO 4217 numeric code for THB.
    ..write(_field('53', '764'));
  if (amount != null) {
    // Transaction Amount. Absent when the payer enters the amount.
    data.write(_field('54', amount.toString()));
  }
  // The CRC covers every field plus the CRC's own ID and length.
  data.write('6304');
  final withoutChecksum = data.toString();
  return withoutChecksum + crc16(withoutChecksum);
}

/// Encodes one EMVCo ID / length / value data object.
String _field(String id, String value) {
  if (value.isEmpty || value.length > 99) {
    throw ArgumentError.value(
      value.length,
      'value.length',
      'Field $id must be 1 to 99 characters long',
    );
  }
  return '$id${value.length.toString().padLeft(2, '0')}$value';
}

/// CRC-16/CCITT-FALSE (polynomial 0x1021, initial value 0xFFFF, no
/// reflection, no final XOR) of the UTF-8 bytes of [data], as 4 uppercase
/// hexadecimal digits. This is the checksum EMVCo specifies for tag 63.
String crc16(String data) {
  var crc = 0xFFFF;
  for (final byte in utf8.encode(data)) {
    var x = ((crc >> 8) ^ byte) & 0xFF;
    x ^= x >> 4;
    crc = ((crc << 8) ^ (x << 12) ^ (x << 5) ^ x) & 0xFFFF;
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}
