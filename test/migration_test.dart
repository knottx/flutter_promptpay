// Checks the 0.0.1 -> 0.1.0 mapping in README.md "Migrating from 0.0.1":
// where 0.0.1 produced a valid payload, the replacement call produces the
// same one; where 0.0.1 was wrong, the replacement produces the fixed one.
// Expected payloads come from the promptpay-qr test suite
// (dtinth/promptpay-qr, MIT) and tool/reference_payloads.py.

import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('same payload as 0.0.1', () {
    test('PromptPay.mobileNumber(mobileNumber: id, amount: 0)', () {
      // promptpay-qr: "Local phone number".
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient.mobileNumber('0801234567'),
        ),
        '00020101021129370016A000000677010111011300668012345675802TH'
        '530376463046197',
      );
    });

    test('PromptPay.generate for an e-wallet ID', () {
      // promptpay-qr: "eWallet ID"; also the 0.0.1 test vector.
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient(
            PromptPayAccountType.eWalletId,
            '012345678901234',
          ),
        ),
        '00020101021129390016A00000067701011103150123456789012345802TH'
        '530376463049781',
      );
      // tool/reference_payloads.py; also the 0.0.1 test vector for amount 50.
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient(
            PromptPayAccountType.eWalletId,
            '012345678901234',
          ),
          amount: PromptPayAmount.satang(5000),
        ),
        '00020101021229390016A00000067701011103150123456789012345802TH'
        '5303764540550.0063048F3D',
      );
    });

    test('PromptPayAccountType ids', () {
      expect(
        PromptPayAccountType.values.map((type) => type.id),
        ['01', '02', '03'],
      );
    });
  });

  group('fixed since 0.0.1', () {
    test('mobile numbers use the 13-digit 0066 form', () {
      // 0.0.1 PromptPay.generate and PromptPayQrImageView wrote the 10 local
      // digits: ...29340016A00000067701011101100123456789...6304E36B.
      // tool/reference_payloads.py: mobile 0123456789.
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient(
            PromptPayAccountType.mobileNumber,
            '0123456789',
          ),
        ),
        '00020101021129370016A000000677010111011300661234567895802TH'
        '530376463047CC1',
      );
    });

    test('national IDs need a valid check digit', () {
      // 0.0.1 accepted 0123456789012 and emitted a 3-digit CRC ("CBD").
      expect(
        () => PromptPayRecipient(
          PromptPayAccountType.nationalId,
          '0123456789012',
        ),
        throwsFormatException,
      );
    });

    test('invalid IDs throw instead of having non-digits stripped', () {
      for (final id in ['', '081-234-567x', '081234567']) {
        expect(
          () => PromptPayRecipient(PromptPayAccountType.mobileNumber, id),
          throwsFormatException,
          reason: id,
        );
      }
    });
  });
}
