## 0.1.0

This release replaces the 0.0.1 API, which could generate QR codes that
banking apps reject. It is a breaking release; see "Migrating from 0.0.1" in
the README.

### Breaking changes

- Removed `PromptPayQrImageView`. Use `PromptPayQrView`, which takes a
  `PromptPayRecipient`, an optional `PromptPayAmount` and `size` instead of
  an account number, a `double` amount and `qrSize`.
- Removed `PromptPay.generate`, `PromptPay.mobileNumber`, `PromptPay.nationalId`
  and `PromptPay.eWalletId`. Use `PromptPay.payload`.
- Amounts are exact `PromptPayAmount` values instead of `double`s. "No preset
  amount" is a `null` amount instead of `0`.
- Removed `PromptPayAccountType.aid`, `bankAccount` and `ota`. `aid` is the
  PromptPay application ID, the standard reserves `bankAccount` for future
  use, and `ota` is only used in customer-presented codes.
- `PromptPay` is an `abstract final class` with only static members, so it can
  no longer be instantiated or extended.
- `PromptPayAccountType.id` is a field instead of a getter. Reading it works
  as before.

### Fixed

Problems in 0.0.1 output that the new API does not have:

- The CRC (tag `63`) is always 4 hex digits. 0.0.1 dropped leading zeros, so
  about 1 in 16 payloads, such as the one for tax ID `0123456789012`, were
  malformed.
- Mobile numbers are always encoded in the 13-digit `0066` form required by
  the Thai QR Code Payment Standard. 0.0.1's `PromptPay.generate` and
  `PromptPayQrImageView` wrote the 10 local digits, which banking apps reject.
- IDs are validated instead of having every non-digit stripped: mobile numbers
  must be 10 local digits or `+66`/`66`/`0066` plus 9 digits, national and tax
  IDs 13 digits with a valid check digit, e-wallet IDs 15 digits. Invalid IDs
  throw `FormatException`.
- Amounts are exact and validated. 0.0.1 silently dropped negative and NaN
  amounts, wrote `0.001` as `0.00`, rounded `10.005`, and could write
  `Infinity` or amounts longer than the 13-character field.
- The QR code is drawn black on opaque white with a 4-module quiet zone and
  error correction level M. 0.0.1 used a transparent background, which made
  the code invisible in dark mode, and a fixed 10-pixel margin.

### Added

- `PromptPayRecipient`: a validated recipient, created with `mobileNumber`,
  `nationalId`, `eWalletId` or `PromptPayRecipient(type, id)`. Its
  `toString` masks the ID.
- `PromptPayAmount`: an exact amount in satang, created with
  `PromptPayAmount.satang`, `PromptPayAmount.parse` or
  `PromptPayAmount.tryParse`. Parsing rejects locale-specific formats instead
  of guessing.
- `PromptPay.payload(recipient:, amount:)`: returns the payload string for
  custom renderers.
- `PromptPayQrView`: the QR code widget, with `size` and `semanticsLabel`.
- Error messages never contain the rejected ID.

### Other changes

- Changed the license from BSD-3-Clause to MIT. Version 0.0.1 remains
  available under BSD-3-Clause.
- Raised the Flutter constraint to `>=3.19.0` to match the existing Dart
  `>=3.3.3` constraint.
- Removed the unused `uses-material-design` setting and added repository,
  issue tracker and topics to the package metadata.
- Rewrote the README and the example app.

## 0.0.1

- initial release.
