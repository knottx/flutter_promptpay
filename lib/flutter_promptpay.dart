/// Generate Thai PromptPay QR codes.
///
/// - [PromptPayRecipient]: a validated mobile number, national ID or tax ID,
///   or e-wallet ID.
/// - [PromptPayAmount]: an exact preset amount in THB.
/// - [PromptPay.payload]: the QR payload string, for your own renderer.
/// - [PromptPayQrView]: a widget that renders the QR code.
library;

export 'src/promptpay_account_type.dart';
export 'src/promptpay_amount.dart';
export 'src/promptpay_generate.dart';
export 'src/promptpay_qr_view.dart';
export 'src/promptpay_recipient.dart';
