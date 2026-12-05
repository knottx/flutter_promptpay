import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PromptPayAmount.satang', () {
    test('formats with exactly two decimals', () {
      expect(PromptPayAmount.satang(1).toString(), '0.01');
      expect(PromptPayAmount.satang(10).toString(), '0.10');
      expect(PromptPayAmount.satang(100).toString(), '1.00');
      expect(PromptPayAmount.satang(15050).toString(), '150.50');
      expect(PromptPayAmount.satang(123456789).toString(), '1234567.89');
    });

    test('largest amount fits the 13-character EMVCo field', () {
      final max = PromptPayAmount.satang(PromptPayAmount.maxSatang);
      expect(max.toString(), '9999999999.99');
      expect(max.toString(), hasLength(13));
    });

    test('rejects zero, negative and too large values', () {
      for (final satang in [0, -1, PromptPayAmount.maxSatang + 1]) {
        expect(
          () => PromptPayAmount.satang(satang),
          throwsRangeError,
          reason: '$satang',
        );
      }
    });
  });

  group('PromptPayAmount.parse', () {
    test('accepts plain decimal baht', () {
      const valid = {
        '150': 15000,
        '150.5': 15050,
        '150.50': 15050,
        '0.01': 1,
        '007.10': 710,
        ' 42 ': 4200,
        '9999999999.99': PromptPayAmount.maxSatang,
      };
      valid.forEach((input, satang) {
        expect(PromptPayAmount.parse(input).satang, satang, reason: input);
      });
    });

    test('rejects input that would need rounding or locale guessing', () {
      const invalid = [
        '', // empty
        '0', // zero: leave the amount out instead
        '0.00',
        '150.505', // more than two decimals
        '150.500',
        '150,50', // comma decimal separator
        '1,000.00', // thousands separator
        '1 000', // space separator
        '-1', // sign
        '+1',
        '1e3', // exponent
        '.50', // no integer digit
        '150.', // no decimal digit
        'NaN',
        'Infinity',
        '10000000000', // larger than 9999999999.99
        '๑๕๐', // Thai digits
      ];
      for (final input in invalid) {
        expect(
          () => PromptPayAmount.parse(input),
          throwsFormatException,
          reason: input,
        );
        expect(PromptPayAmount.tryParse(input), isNull, reason: input);
      }
    });

    test('tryParse returns the same value as parse', () {
      expect(PromptPayAmount.tryParse('150.50'), PromptPayAmount.satang(15050));
    });
  });

  test('equality uses the satang value', () {
    expect(PromptPayAmount.parse('1.5'), PromptPayAmount.parse('1.50'));
    expect(
      PromptPayAmount.parse('1.5').hashCode,
      PromptPayAmount.satang(150).hashCode,
    );
    expect(PromptPayAmount.parse('1.5'), isNot(PromptPayAmount.satang(15)));
  });
}
