import 'package:flutter_promptpay/flutter_promptpay.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Shows a PromptPay QR code for each amount flow, and the raw payload.
class ExampleApp extends StatelessWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample ID only: not a real Thai mobile number. Replace it with your own
    // PromptPay ID to test with a banking app.
    final recipient = PromptPayRecipient.mobileNumber('000-000-0000');
    final amount = PromptPayAmount.parse('150.50');

    return MaterialApp(
      title: 'flutter_promptpay example',
      home: Scaffold(
        appBar: AppBar(title: const Text('flutter_promptpay example')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                // 1. The payer types the amount in their banking app.
                const Text('Payer enters the amount'),
                const SizedBox(height: 8),
                PromptPayQrView(recipient: recipient, size: 240),
                const SizedBox(height: 32),

                // 2. The amount is preset.
                Text('Preset amount: $amount THB'),
                const SizedBox(height: 8),
                PromptPayQrView(
                  recipient: recipient,
                  amount: amount,
                  size: 240,
                ),
                const SizedBox(height: 32),

                // 3. The raw payload, for your own QR renderer.
                const Text('Payload of the preset-amount QR code'),
                const SizedBox(height: 8),
                SelectableText(
                  PromptPay.payload(recipient: recipient, amount: amount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
