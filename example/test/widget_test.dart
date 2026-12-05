import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_promptpay_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows both amount flows and the payload', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    final views = tester
        .widgetList<PromptPayQrView>(find.byType(PromptPayQrView))
        .toList();
    expect(views, hasLength(2));
    expect(views[0].amount, isNull);
    expect(views[1].amount, PromptPayAmount.satang(15050));
    expect(find.text('Preset amount: 150.50 THB'), findsOneWidget);

    // tool/reference_payloads.py: mobile 0000000000, 150.50 THB.
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      '00020101021229370016A000000677010111011300660000000005802TH'
      '53037645406150.5063040FB0',
    );
  });
}
