# flutter_promptpay

Generate Thai PromptPay QR codes in Flutter. The package builds the payment
payload defined by the Bank of Thailand's Thai QR Code Payment Standard, which
is based on EMVCo's Merchant-Presented Mode, and renders it as a QR code that
Thai banking apps can scan.

- Receive money with a mobile number, national ID or tax ID, or e-wallet ID.
- Let the payer enter the amount, or preset an exact amount in THB.
- Get the raw payload string if you want to use your own QR renderer.
- Invalid input throws a clear error instead of producing a QR code that
  banking apps reject.

## Installation

```sh
flutter pub add flutter_promptpay
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_promptpay/flutter_promptpay.dart';

class PromptPayQrExamples extends StatelessWidget {
  const PromptPayQrExamples({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample ID only. Replace it with your own PromptPay ID.
    final recipient = PromptPayRecipient.mobileNumber('000-000-0000');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. The payer types the amount in their banking app.
        PromptPayQrView(recipient: recipient, size: 240),

        // 2. The amount is preset to 150.50 THB.
        PromptPayQrView(
          recipient: recipient,
          amount: PromptPayAmount.parse('150.50'),
          size: 240,
        ),
      ],
    );
  }
}
```

### Raw payload

```dart
final String payload = PromptPay.payload(
  recipient: PromptPayRecipient.mobileNumber('000-000-0000'),
  amount: PromptPayAmount.satang(15050), // Optional. 150.50 THB.
);
```

Encode `payload` as text with any QR library. Keep a light margin (quiet zone)
of at least 4 modules, dark modules on a light background, and error
correction level M or higher.

## Recipients

| Constructor                       | Accepted input                                                                                                                                                                        | Encoded as        |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------- |
| `PromptPayRecipient.mobileNumber` | 10 digits starting with `0` (`081-234-5678`), or `+66` / `66` / `0066` followed by the 9 digits after the `0` (`+66 81 234 5678`). Spaces, hyphens, dots and parentheses are ignored. | `0066` + 9 digits |
| `PromptPayRecipient.nationalId`   | 13-digit Thai national ID or tax ID with a valid check digit. Spaces and hyphens are ignored.                                                                                         | 13 digits         |
| `PromptPayRecipient.eWalletId`    | 15-digit e-wallet ID. Spaces and hyphens are ignored.                                                                                                                                 | 15 digits         |

`PromptPayRecipient(type, id)` does the same from a `PromptPayAccountType`.

Mobile numbers are only rewritten from one of the forms above to the `0066`
form. Anything that would need guessing, such as `+66 081 234 5678`, is
rejected.

Validation checks the format only. When the payer scans the code, the banking
app looks the ID up in PromptPay and shows the registered name.

Not supported: bank account numbers (reserved for future use in the
standard), Bill Payment (tag 30), and customer-presented QR codes.

## Amounts

| `amount`          | Payer experience                                       | Payload                                                        |
| ----------------- | ------------------------------------------------------ | -------------------------------------------------------------- |
| `null` (default)  | The payer types the amount. The QR code can be reused. | Static (`010211`), no amount field                             |
| `PromptPayAmount` | The amount is pre-filled.                              | Dynamic (`010212`), amount with two decimals, such as `150.50` |

Create amounts exactly:

- `PromptPayAmount.satang(15050)` for 150.50 THB (1 THB = 100 satang).
- `PromptPayAmount.parse('150.50')`, or `PromptPayAmount.tryParse(text)` for
  form input.

Amounts range from 0.01 to 9,999,999,999.99 THB, the most that fits the
13-character EMVCo field. `parse` accepts digits with an optional `.` and up to
two decimals. It rejects `150,50`, `1,000`, `-5`, `1e3` and `150.505` instead
of rounding or guessing, so the payload never depends on the device locale.

## Errors

| Problem                                               | Error             |
| ----------------------------------------------------- | ----------------- |
| Invalid mobile number, national ID or e-wallet ID     | `FormatException` |
| Invalid amount string                                 | `FormatException` |
| `PromptPayAmount.satang` outside 1 to 999,999,999,999 | `RangeError`      |

Messages never include the rejected ID, so they are safe to log or show to the
user. `PromptPayRecipient.toString()` masks all but the last four digits.

```dart
String? validateMobileNumber(String? value) {
  try {
    PromptPayRecipient.mobileNumber(value ?? '');
    return null;
  } on FormatException catch (error) {
    return error.message;
  }
}
```

## Displaying the QR code

`PromptPayQrView` always draws black modules on white with a 4-module quiet
zone and error correction level M, so it stays readable in dark mode.

- `size`: width and height in logical pixels, including the quiet zone. When
  `null`, the widget fills the shortest side of its constraints.
- `semanticsLabel`: read by screen readers. Defaults to
  `PromptPay QR code`, plus the amount when one is set.

The QR code reveals your PromptPay ID, such as your phone number or national
ID, to anyone who can see it.

## A QR code is not a payment confirmation

Showing a QR code does not mean you have been paid. The payload contains only
the recipient and the optional amount, with no transaction reference, and
this package cannot see whether a transfer happened. Confirm that money
arrived through your bank: a notification from your banking app, your account
statement, or an API from your bank or payment provider. A payer's screenshot
of a transfer slip is not proof; slips can be faked.

## Testing with a banking app

The sample ID `000-000-0000` used in this README and the example app is not a
real Thai mobile number, so no transfer can go through to it. To test for real
without sending money:

1. Replace the sample ID in `example/lib/main.dart` with your own PromptPay ID
   and run the example app.
2. Scan a QR code with a Thai banking app.
3. On the review screen, check that the recipient name is the one registered
   to your ID and, for a preset amount, that the amount matches.
4. Go back or cancel. No money moves until you confirm the transfer.

## Migrating from 0.0.1

0.1.0 replaces the 0.0.1 API. Recipients are `PromptPayRecipient` values,
amounts are exact `PromptPayAmount` values, and an amount of `0` becomes no
`amount` at all.

| 0.0.1                                                                          | 0.1.0                                                                                                            |
| ------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| `PromptPayQrImageView.mobileNumber(accountNumber: id, amount: 0, qrSize: 200)` | `PromptPayQrView(recipient: PromptPayRecipient.mobileNumber(id), size: 200)`                                     |
| `PromptPayQrImageView.nationalId(accountNumber: id, amount: 50, qrSize: 200)`  | `PromptPayQrView(recipient: PromptPayRecipient.nationalId(id), amount: PromptPayAmount.satang(5000), size: 200)` |
| `PromptPayQrImageView(accountNumber: id, accountType: type, amount: 0)`        | `PromptPayQrView(recipient: PromptPayRecipient(type, id))`                                                       |
| `PromptPay.generate(accountNumber: id, accountType: type, amount: 50)`         | `PromptPay.payload(recipient: PromptPayRecipient(type, id), amount: PromptPayAmount.satang(5000))`               |
| `PromptPay.mobileNumber(mobileNumber: id, amount: 0)`                          | `PromptPay.payload(recipient: PromptPayRecipient.mobileNumber(id))`                                              |

If your amounts are `double`s, don't convert them to satang by multiplying
and rounding. Create the amount from the user's input with
`PromptPayAmount.parse`, or keep amounts as whole satang.

`PromptPayAccountType.aid`, `bankAccount` and `ota` are removed. They were
never valid recipients.

Payloads differ from 0.0.1 only where 0.0.1 was wrong:

- Mobile numbers are encoded as `0066` plus 9 digits. 0.0.1's
  `PromptPay.generate` and `PromptPayQrImageView` wrote the 10 local digits,
  which banking apps reject.
- The checksum is always 4 hex digits. 0.0.1 dropped leading zeros, breaking
  about 1 in 16 payloads.
- Invalid IDs throw a `FormatException` instead of having their non-digits
  stripped.

See the [changelog](CHANGELOG.md) for the full list.

## References

- Bank of Thailand,
  [Policy Guideline: Standardized Thai QR Code for Payment Transactions](https://www.bot.or.th/content/dam/bot/fipcs/documents/FPG/2562/EngPDF/25620084.pdf)
  (17 April 2019), Attachment 1: Thai QR Code Payment Standard.
- EMVCo,
  [EMV QR Code Specification for Payment Systems: Merchant-Presented Mode](https://www.emvco.com/specifications/emv-qr-code-specification-for-payment-systems-emv-qrcps-merchant-presented-mode/).

This package is not affiliated with or endorsed by the Bank of Thailand,
PromptPay or EMVCo.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
