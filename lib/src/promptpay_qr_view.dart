import 'package:flutter/widgets.dart';
import 'package:flutter_promptpay/src/promptpay_amount.dart';
import 'package:flutter_promptpay/src/promptpay_generate.dart';
import 'package:flutter_promptpay/src/promptpay_recipient.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// A PromptPay QR code that Thai banking apps can scan.
///
/// The code is always drawn black on white with a light margin (quiet zone)
/// four modules wide, so it stays readable on dark themes and colored
/// backgrounds. It uses error correction level M.
///
/// ```dart
/// // The payer enters the amount.
/// PromptPayQrView(recipient: PromptPayRecipient.mobileNumber('0812345678'))
///
/// // The amount is preset to 150.50 THB.
/// PromptPayQrView(
///   recipient: PromptPayRecipient.mobileNumber('0812345678'),
///   amount: PromptPayAmount.parse('150.50'),
/// )
/// ```
class PromptPayQrView extends StatelessWidget {
  /// Creates a QR code that pays [recipient], optionally a preset [amount].
  const PromptPayQrView({
    super.key,
    required this.recipient,
    this.amount,
    this.size,
    this.semanticsLabel,
  });

  /// Who receives the payment.
  final PromptPayRecipient recipient;

  /// The amount to pre-fill, or `null` to let the payer enter it.
  final PromptPayAmount? amount;

  /// The width and height in logical pixels, including the quiet zone.
  ///
  /// When `null`, the widget fills the shortest side of its constraints.
  final double? size;

  /// The label read by screen readers.
  ///
  /// Defaults to `PromptPay QR code`, followed by the amount when one is set.
  final String? semanticsLabel;

  static const int _quietZoneModules = 4;
  static const Color _dark = Color(0xFF000000);
  static const Color _light = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode.fromData(
      data: PromptPay.payload(recipient: recipient, amount: amount),
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final label = semanticsLabel ??
        (amount == null
            ? 'PromptPay QR code'
            : 'PromptPay QR code for $amount baht');

    final Widget code;
    if (size != null) {
      code = _QrSymbol(qrCode: qrCode, side: size!);
    } else {
      code = LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.biggest.shortestSide;
          if (!side.isFinite) {
            throw FlutterError(
              'PromptPayQrView has unbounded width and height.\n'
              'Set PromptPayQrView.size, or place the widget where its width '
              'or height is bounded.',
            );
          }
          return _QrSymbol(qrCode: qrCode, side: side);
        },
      );
    }
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: ExcludeSemantics(child: code),
    );
  }
}

class _QrSymbol extends StatelessWidget {
  const _QrSymbol({required this.qrCode, required this.side});

  final QrCode qrCode;
  final double side;

  @override
  Widget build(BuildContext context) {
    final modules = qrCode.moduleCount + 2 * PromptPayQrView._quietZoneModules;
    // QrPainter snaps the module size to 0.5 logical pixels. Choosing a size
    // it keeps unchanged makes the quiet zone exactly four modules wide.
    var module = (side * 2 / modules).floorToDouble() / 2;
    if (module == 0) module = side / modules;

    return SizedBox.square(
      dimension: side,
      child: ColoredBox(
        color: PromptPayQrView._light,
        child: Center(
          child: QrImageView.withQr(
            qr: qrCode,
            size: module * modules,
            padding: EdgeInsets.all(
              module * PromptPayQrView._quietZoneModules,
            ),
            backgroundColor: PromptPayQrView._light,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: PromptPayQrView._dark,
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: PromptPayQrView._dark,
            ),
          ),
        ),
      ),
    );
  }
}
