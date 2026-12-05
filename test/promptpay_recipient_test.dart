import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PromptPayRecipient.mobileNumber', () {
    test('normalizes accepted forms to 0066 plus 9 digits', () {
      const forms = [
        '0812345678',
        '081-234-5678',
        '081 234 5678',
        '081.234.5678',
        '(081) 234-5678',
        ' 0812345678 ',
        '+66812345678',
        '+66 81 234 5678',
        '+66-81-234-5678',
        '66812345678',
        '0066812345678',
        '00 66 81 234 5678',
      ];
      for (final form in forms) {
        final recipient = PromptPayRecipient.mobileNumber(form);
        expect(recipient.type, PromptPayAccountType.mobileNumber, reason: form);
        expect(recipient.value, '0066812345678', reason: form);
      }
    });

    test('rejects forms that would need guessing or are not mobile numbers',
        () {
      const invalid = [
        '', // empty
        '081234567', // 9 digits: too short
        '08123456789', // 11 digits starting with 0
        '+66 081 234 5678', // trunk 0 after the country code
        '+0812345678', // "+" without country code 66
        '+65 8123 4567', // not Thailand
        '812345678', // missing the leading 0
        '0812345678 ext 2', // letters
        '๐๘๑๒๓๔๕๖๗๘', // Thai digits
        '081_234_5678', // unsupported separator
        '+', // nothing after "+"
      ];
      for (final input in invalid) {
        expect(
          () => PromptPayRecipient.mobileNumber(input),
          throwsFormatException,
          reason: input,
        );
      }
    });
  });

  group('PromptPayRecipient.nationalId', () {
    test('accepts 13 digits with a valid check digit', () {
      // Check digit of 000000000000 is 1; of 123456789012 is 1.
      expect(
        PromptPayRecipient.nationalId('0000000000001').value,
        '0000000000001',
      );
      expect(
        PromptPayRecipient.nationalId('1-2345-67890-12-1').value,
        '1234567890121',
      );
      expect(
        PromptPayRecipient.nationalId(' 1 2345 67890 12 1 ').value,
        '1234567890121',
      );
    });

    test('rejects a wrong check digit', () {
      expect(
        () => PromptPayRecipient.nationalId('1234567890123'),
        throwsA(
          isFormatException.having(
            (e) => e.message,
            'message',
            contains('check digit'),
          ),
        ),
      );
    });

    test('rejects wrong lengths and non-digits', () {
      for (final input in [
        '',
        '000000000001',
        '00000000000001',
        'A000000000001',
      ]) {
        expect(
          () => PromptPayRecipient.nationalId(input),
          throwsFormatException,
          reason: input,
        );
      }
    });
  });

  group('PromptPayRecipient.eWalletId', () {
    test('accepts 15 digits', () {
      expect(
        PromptPayRecipient.eWalletId('000-000000-000000').value,
        '000000000000000',
      );
    });

    test('rejects wrong lengths and non-digits', () {
      for (final input in [
        '',
        '00000000000000',
        '0000000000000000',
        '00000000000000X',
      ]) {
        expect(
          () => PromptPayRecipient.eWalletId(input),
          throwsFormatException,
          reason: input,
        );
      }
    });
  });

  test('PromptPayRecipient() dispatches on the account type', () {
    expect(
      PromptPayRecipient(PromptPayAccountType.mobileNumber, '0000000000'),
      PromptPayRecipient.mobileNumber('0000000000'),
    );
    expect(
      PromptPayRecipient(PromptPayAccountType.nationalId, '0000000000001'),
      PromptPayRecipient.nationalId('0000000000001'),
    );
    expect(
      PromptPayRecipient(PromptPayAccountType.eWalletId, '000000000000000'),
      PromptPayRecipient.eWalletId('000000000000000'),
    );
  });

  test('error messages do not contain the rejected ID', () {
    const secret = '0899999999X';
    for (final create in [
      PromptPayRecipient.mobileNumber,
      PromptPayRecipient.nationalId,
      PromptPayRecipient.eWalletId,
    ]) {
      try {
        create(secret);
        fail('Expected a FormatException');
      } on FormatException catch (e) {
        expect(e.toString(), isNot(contains('0899999999')));
        expect(e.source, isNull);
      }
    }
  });

  test('toString masks all but the last four digits', () {
    expect(
      PromptPayRecipient.mobileNumber('0812345678').toString(),
      'PromptPayRecipient(mobileNumber, *********5678)',
    );
  });

  test('equality uses type and normalized value', () {
    expect(
      PromptPayRecipient.mobileNumber('081-234-5678'),
      PromptPayRecipient.mobileNumber('+66 81 234 5678'),
    );
    expect(
      PromptPayRecipient.mobileNumber('081-234-5678').hashCode,
      PromptPayRecipient.mobileNumber('+66 81 234 5678').hashCode,
    );
  });
}
