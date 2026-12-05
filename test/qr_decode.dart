import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zxing2/qrcode.dart';

/// Pixels of a rendered widget, captured from a [RepaintBoundary].
class RenderedImage {
  RenderedImage._(this.width, this.height, this._rgba);

  /// Captures the [RepaintBoundary] found by [finder] at 1 pixel per logical
  /// pixel.
  static Future<RenderedImage> capture(
    WidgetTester tester,
    Finder finder,
  ) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
    final rgba = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    });
    return RenderedImage._(
      boundary.size.width.round(),
      boundary.size.height.round(),
      rgba!,
    );
  }

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  final ByteData _rgba;

  /// The pixel at ([x], [y]) as 0xAARRGGBB.
  int argb(int x, int y) {
    final i = (y * width + x) * 4;
    return _rgba.getUint8(i + 3) << 24 |
        _rgba.getUint8(i) << 16 |
        _rgba.getUint8(i + 1) << 8 |
        _rgba.getUint8(i + 2);
  }

  /// Decodes the QR code in the image with ZXing.
  String decodeQr() {
    final pixels = Int32List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        pixels[y * width + x] = argb(x, y);
      }
    }
    final source = RGBLuminanceSource(width, height, pixels);
    return QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source))).text;
  }

  /// The smallest rectangle containing every pixel darker than mid-grey
  /// inside [area].
  Rect darkBounds(Rect area) {
    var left = width, top = height, right = -1, bottom = -1;
    for (var y = area.top.toInt(); y < area.bottom; y++) {
      for (var x = area.left.toInt(); x < area.right; x++) {
        if (_luminance(argb(x, y)) < 128) {
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
    }
    return Rect.fromLTRB(
      left.toDouble(),
      top.toDouble(),
      right + 1.0,
      bottom + 1.0,
    );
  }

  static int _luminance(int argb) =>
      ((argb >> 16 & 0xFF) + (argb >> 8 & 0xFF) + (argb & 0xFF)) ~/ 3;
}
