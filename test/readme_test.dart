// Compiles and runs the code shown in README.md. The regions between the
// #docregion markers must appear verbatim in README.md; the first test fails
// if they drift apart.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// #docregion quick-start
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
// #enddocregion quick-start

// #docregion raw-payload
final String payload = PromptPay.payload(
  recipient: PromptPayRecipient.mobileNumber('000-000-0000'),
  amount: PromptPayAmount.satang(15050), // Optional. 150.50 THB.
);
// #enddocregion raw-payload

// #docregion validator
String? validateMobileNumber(String? value) {
  try {
    PromptPayRecipient.mobileNumber(value ?? '');
    return null;
  } on FormatException catch (error) {
    return error.message;
  }
}
// #enddocregion validator

String _region(String source, String name) {
  final start = source.indexOf('// #docregion $name\n');
  final end = source.indexOf('// #enddocregion $name');
  return source.substring(source.indexOf('\n', start) + 1, end).trim();
}

List<String> _dartBlocks(String markdown) => RegExp(r'```dart\n([\s\S]*?)```')
    .allMatches(markdown)
    .map((match) => match.group(1)!.trim())
    .toList();

void main() {
  test('README code blocks match the code compiled here', () {
    final source = File('test/readme_test.dart').readAsStringSync();
    final blocks = _dartBlocks(File('README.md').readAsStringSync());
    for (final name in ['quick-start', 'raw-payload', 'validator']) {
      expect(blocks, contains(_region(source, name)), reason: name);
    }
  });

  testWidgets('quick start builds both payment flows', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: PromptPayQrExamples()),
      ),
    );
    final views = tester
        .widgetList<PromptPayQrView>(find.byType(PromptPayQrView))
        .toList();
    expect(views, hasLength(2));
    expect(views[0].amount, isNull);
    expect(views[1].amount, PromptPayAmount.satang(15050));
    expect(views[0].recipient.value, '0066000000000');
  });

  test('raw payload matches the reference payload', () {
    // tool/reference_payloads.py: mobile 0000000000, 150.50 THB.
    expect(
      payload,
      '00020101021229370016A000000677010111011300660000000005802TH'
      '53037645406150.5063040FB0',
    );
  });

  test('validator returns the library message', () {
    expect(validateMobileNumber('081-234-5678'), isNull);
    expect(validateMobileNumber('12345'), startsWith('A Thai mobile number'));
  });
}
