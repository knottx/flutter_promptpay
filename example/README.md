# flutter_promptpay example

A one-screen app that shows how to use the package:

1. A QR code where the payer enters the amount.
2. A QR code with a preset amount of 150.50 THB.
3. The raw payload string, for your own QR renderer.

All the code is in [lib/main.dart](lib/main.dart).

The sample ID `000-000-0000` is not a real Thai mobile number, so no transfer
can go through to it. To try a real scan, replace it with your own PromptPay
ID, scan the code with a Thai banking app, check the name and amount on the
review screen, then cancel. Nothing is paid until you confirm in the banking
app.

## Run

Requires Flutter 3.47 or later, because the app uses `package:material_ui`.

```sh
flutter run
```
