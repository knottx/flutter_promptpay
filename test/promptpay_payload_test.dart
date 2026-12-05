import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_promptpay/src/promptpay_payload.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tlv.dart';

void main() {
  group('reference payloads from independent sources', () {
    // Blognone, https://www.blognone.com/node/95133 (2017), the article the
    // open-source PromptPay encoders cite. It quotes this payload, made by
    // Digio's PromptPay QR web tool for the fake number 000-000-0000, and
    // derives CRC 8956 with crc16xmodem(..., 0xffff).
    test('Blognone: mobile 000-000-0000, payer enters amount', () {
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient.mobileNumber('000-000-0000'),
        ),
        '00020101021129370016A000000677010111011300660000000005802TH'
        '530376463048956',
      );
    });

    // dtinth/promptpay-qr (MIT), index.test.js, the reference JavaScript
    // implementation behind promptpay2.me.
    test('promptpay-qr: mobile 000-000-0000 with 4.22 THB', () {
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient.mobileNumber('000-000-0000'),
          amount: PromptPayAmount.parse('4.22'),
        ),
        '00020101021229370016A000000677010111011300660000000005802TH'
        '530376454044.226304E469',
      );
    });

    test('promptpay-qr: international mobile +66-89-123-4567', () {
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient.mobileNumber('+66-89-123-4567'),
        ),
        '00020101021129370016A000000677010111011300668912345675802TH'
        '5303764630429C1',
      );
    });

    test('promptpay-qr: e-wallet ID 012345678901234', () {
      expect(
        PromptPay.payload(
          recipient: PromptPayRecipient.eWalletId('012345678901234'),
        ),
        '00020101021129390016A00000067701011103150123456789012345802TH'
        '530376463049781',
      );
    });

    // promptpay-qr's tax ID vector fails the Thai check digit, which
    // PromptPayRecipient enforces, so it goes through the internal encoder.
    // Its CRC (0CBD) also covers zero padding: 0.0.1 emitted "CBD".
    test('promptpay-qr: tax ID 0123456789012 (encoder only)', () {
      expect(
        encodePromptPayPayload(
          type: PromptPayAccountType.nationalId,
          value: '0123456789012',
        ),
        '00020101021129370016A000000677010111021301234567890125802TH'
        '530376463040CBD',
      );
    });

    // kittinan/php-promptpay-qr (MIT), tests/PromptPayTest.php.
    test('php-promptpay-qr: ID 1234567890123 with 420 THB (encoder only)', () {
      expect(
        encodePromptPayPayload(
          type: PromptPayAccountType.nationalId,
          value: '1234567890123',
          amount: PromptPayAmount.parse('420'),
        ),
        '00020101021229370016A000000677010111021312345678901235802TH'
        '53037645406420.006304BF7B',
      );
    });
  });

  group('reference payloads computed by tool/reference_payloads.py', () {
    // A separate Python encoder using binascii.crc_hqx; see the script.
    const cases = {
      'mobile, 150.50 THB': (
        '0000000000',
        PromptPayAccountType.mobileNumber,
        '150.50',
        '00020101021229370016A000000677010111011300660000000005802TH'
            '53037645406150.5063040FB0',
      ),
      'national ID, no amount': (
        '0000000000001',
        PromptPayAccountType.nationalId,
        null,
        '00020101021129370016A000000677010111021300000000000015802TH'
            '530376463045B0E',
      ),
      'national ID, 150.50 THB': (
        '0000000000001',
        PromptPayAccountType.nationalId,
        '150.50',
        '00020101021229370016A000000677010111021300000000000015802TH'
            '53037645406150.506304F65A',
      ),
      'e-wallet, no amount': (
        '000000000000000',
        PromptPayAccountType.eWalletId,
        null,
        '00020101021129390016A00000067701011103150000000000000005802TH'
            '530376463042005',
      ),
      'e-wallet, 150.50 THB': (
        '000000000000000',
        PromptPayAccountType.eWalletId,
        '150.50',
        '00020101021229390016A00000067701011103150000000000000005802TH'
            '53037645406150.506304FEB8',
      ),
      'mobile, smallest amount 0.01 THB': (
        '0000000000',
        PromptPayAccountType.mobileNumber,
        '0.01',
        '00020101021229370016A000000677010111011300660000000005802TH'
            '530376454040.0163048E96',
      ),
      'mobile, largest amount 9999999999.99 THB': (
        '0000000000',
        PromptPayAccountType.mobileNumber,
        '9999999999.99',
        '00020101021229370016A000000677010111011300660000000005802TH'
            '530376454139999999999.99630460E6',
      ),
    };

    cases.forEach((name, testCase) {
      final (id, type, amount, expected) = testCase;
      test(name, () {
        expect(
          PromptPay.payload(
            recipient: PromptPayRecipient(type, id),
            amount: amount == null ? null : PromptPayAmount.parse(amount),
          ),
          expected,
        );
      });
    });
  });

  group('payload structure', () {
    final recipient = PromptPayRecipient.mobileNumber('0000000000');

    test('payer enters amount: static QR without tag 54', () {
      final fields = parseTlv(PromptPay.payload(recipient: recipient));
      expect(fields.keys, ['00', '01', '29', '58', '53', '63']);
      expect(fields['00'], '01');
      expect(fields['01'], '11');
      expect(fields['58'], 'TH');
      expect(fields['53'], '764');
    });

    test('preset amount: dynamic QR with a two-decimal tag 54', () {
      final fields = parseTlv(
        PromptPay.payload(
          recipient: recipient,
          amount: PromptPayAmount.satang(100000),
        ),
      );
      expect(fields.keys, ['00', '01', '29', '58', '53', '54', '63']);
      expect(fields['01'], '12');
      expect(fields['54'], '1000.00');
    });

    test('tag 29 holds the PromptPay AID and one recipient sub-field', () {
      final ids = {
        PromptPayRecipient.mobileNumber('0000000000'): ('01', 13),
        PromptPayRecipient.nationalId('0000000000001'): ('02', 13),
        PromptPayRecipient.eWalletId('000000000000000'): ('03', 15),
      };
      ids.forEach((recipient, expected) {
        final (subId, length) = expected;
        final account = parseTlv(
          parseTlv(PromptPay.payload(recipient: recipient))['29']!,
        );
        expect(account.keys, ['00', subId]);
        expect(account['00'], 'A000000677010111');
        expect(account[subId], hasLength(length));
        expect(account[subId], recipient.value);
      });
    });

    test('is printable ASCII with a 4-digit uppercase hex CRC', () {
      final payload = PromptPay.payload(
        recipient: recipient,
        amount: PromptPayAmount.parse('99.99'),
      );
      expect(payload, matches(RegExp(r'^[\x20-\x7E]+$')));
      expect(payload, matches(RegExp(r'6304[0-9A-F]{4}$')));
      expect(parseTlv(payload)['63'], hasLength(4));
    });
  });

  group('crc16', () {
    test('CRC-16/CCITT-FALSE check value', () {
      // Catalogue of parametrised CRC algorithms (Greg Cook), CRC-16/IBM-3740:
      // check value for "123456789" is 0x29B1.
      expect(crc16('123456789'), '29B1');
    });

    test('EMVCo MPM specification example', () {
      // EMV QR Code Specification for Payment Systems, Merchant-Presented
      // Mode, v1.0 (July 2017), Annex B.7. Decoded from the hexadecimal form
      // printed there; the CRC covers the UTF-8 bytes of the Chinese text.
      const example = '00020101021229300012D156000000000510A93FO3230Q31280012'
          'D15600000001030812345678520441115802CN5914BEST TRANSPORT6007BEIJI'
          'NG64200002ZH0104最佳运输0202北京540523.7253031565502016233030412340'
          '603***0708A60086670902ME91320016A0112233449988770708123456786304';
      expect(crc16(example), 'A13A');
    });

    test('pads values below 0x1000 to four digits', () {
      // Python: '%04X' % binascii.crc_hqx(b'...6304', 0xFFFF) == '0E2B'.
      expect(
        crc16(
          '00020101021129390016A00000067701011103150000000000000115802TH'
          '53037646304',
        ),
        '0E2B',
      );
    });
  });
}
