/// The kind of PromptPay ID that receives a payment.
///
/// Each value maps to a sub-field of the PromptPay merchant account
/// information (EMVCo tag `29`) defined by the Bank of Thailand's Thai QR Code
/// Payment Standard. Bank accounts (sub-field `04`) are not supported because
/// the standard reserves them for future use.
enum PromptPayAccountType {
  /// A Thai mobile number (`01`).
  mobileNumber('01'),

  /// A 13-digit Thai national ID or tax ID (`02`).
  nationalId('02'),

  /// A 15-digit e-wallet ID (`03`).
  eWalletId('03');

  const PromptPayAccountType(this.id);

  /// The two-digit sub-field ID inside the PromptPay merchant account
  /// information (tag `29`).
  final String id;
}
