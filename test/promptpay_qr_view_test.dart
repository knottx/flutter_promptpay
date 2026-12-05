import 'package:flutter/widgets.dart';
import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'qr_decode.dart';

// Independent reference payloads; see promptpay_payload_test.dart.
const _blognone = '00020101021129370016A000000677010111011300660000000005802'
    'TH530376463048956';
const _preset150 = '00020101021229370016A000000677010111011300660000000005802'
    'TH53037645406150.5063040FB0';

const _boundary = Key('boundary');

Widget _harness(Widget child, {Color background = const Color(0xFF000000)}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: RepaintBoundary(
        key: _boundary,
        child: ColoredBox(
          color: background,
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    ),
  );
}

void main() {
  final recipient = PromptPayRecipient.mobileNumber('000-000-0000');

  group('PromptPayQrView', () {
    testWidgets('renders a scannable QR with no preset amount', (tester) async {
      await tester.pumpWidget(
        _harness(PromptPayQrView(recipient: recipient, size: 240)),
      );
      final image = await RenderedImage.capture(tester, find.byKey(_boundary));
      expect(image.decodeQr(), _blognone);
    });

    testWidgets('renders a scannable QR with a preset amount', (tester) async {
      await tester.pumpWidget(
        _harness(
          PromptPayQrView(
            recipient: recipient,
            amount: PromptPayAmount.parse('150.50'),
            size: 240,
          ),
        ),
      );
      final image = await RenderedImage.capture(tester, find.byKey(_boundary));
      expect(image.decodeQr(), _preset150);
    });

    testWidgets('draws black on opaque white with a 4-module quiet zone',
        (tester) async {
      const size = 240.0;
      // The harness puts a black background around the widget, as a dark
      // theme would.
      await tester.pumpWidget(
        _harness(PromptPayQrView(recipient: recipient, size: size)),
      );
      final image = await RenderedImage.capture(tester, find.byKey(_boundary));

      final moduleCount = QrCode.fromData(
        data: _blognone,
        errorCorrectLevel: QrErrorCorrectLevel.M,
      ).moduleCount;
      final module = (size * 2 / (moduleCount + 8)).floor() / 2;
      final symbol = module * (moduleCount + 8);
      final symbolLeft = 20 + (size - symbol) / 2;

      // The widget itself is opaque white wherever no module is drawn.
      for (final (x, y) in [(20, 20), (259, 20), (20, 259), (259, 259)]) {
        expect(image.argb(x, y), 0xFFFFFFFF, reason: 'corner ($x, $y)');
      }
      // Dark modules start exactly four modules inside the symbol edge.
      final dark = image.darkBounds(const Rect.fromLTWH(20, 20, size, size));
      final quietZone = module * 4;
      expect(dark.left - symbolLeft, closeTo(quietZone, 1));
      expect(dark.top - symbolLeft, closeTo(quietZone, 1));
      expect(dark.width, closeTo(module * moduleCount, 1));
      expect(dark.height, closeTo(module * moduleCount, 1));
      // Modules are pure black.
      expect(
        image.argb(dark.left.toInt() + 1, dark.top.toInt() + 1),
        0xFF000000,
      );
    });

    testWidgets('fills the shortest side when size is null', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [PromptPayQrView(recipient: recipient)],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(PromptPayQrView)),
        const Size(300, 300),
      );
    });

    testWidgets('reports unbounded constraints clearly', (tester) async {
      // Flutter's error widget then overflows the UnconstrainedBox too, so
      // collect every error instead of using tester.takeException.
      final errors = <FlutterErrorDetails>[];
      final previousHandler = FlutterError.onError;
      FlutterError.onError = errors.add;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: UnconstrainedBox(child: PromptPayQrView(recipient: recipient)),
        ),
      );
      FlutterError.onError = previousHandler;
      expect(
        errors.map((error) => error.exceptionAsString()),
        contains(contains('Set PromptPayQrView.size')),
      );
    });

    testWidgets('has an image semantics label with the amount', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          PromptPayQrView(
            recipient: recipient,
            amount: PromptPayAmount.satang(15050),
            size: 200,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PromptPayQrView)),
        matchesSemantics(
          label: 'PromptPay QR code for 150.50 baht',
          isImage: true,
        ),
      );

      await tester.pumpWidget(
        _harness(
          PromptPayQrView(
            recipient: recipient,
            size: 200,
            semanticsLabel: 'Scan to pay',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PromptPayQrView)),
        matchesSemantics(label: 'Scan to pay', isImage: true),
      );
      semantics.dispose();
    });
  });
}
