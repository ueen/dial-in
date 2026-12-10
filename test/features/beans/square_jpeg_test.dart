import 'dart:typed_data';

import 'package:dial_in/features/beans/photo/bean_camera_screen.dart';
import 'package:dial_in/features/beans/photo/square_jpeg.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  Uint8List png(int w, int h) {
    final image = img.Image(width: w, height: h);
    // Left half red, right half blue, to see where the crop landed.
    for (final p in image) {
      p
        ..r = p.x < w / 2 ? 255 : 0
        ..b = p.x < w / 2 ? 0 : 255;
    }
    return img.encodePng(image);
  }

  test('a large landscape photo becomes a centred 720 px JPEG square', () {
    final out = squareJpeg(png(1600, 900));
    expect(img.findDecoderForData(out), isA<img.JpegDecoder>());
    final decoded = img.decodeJpg(out)!;
    expect((decoded.width, decoded.height), (beanPhotoSize, beanPhotoSize));
    // Centred: red on the left edge, blue on the right edge.
    expect(decoded.getPixel(5, 360).r, greaterThan(200));
    expect(decoded.getPixel(714, 360).b, greaterThan(200));
  });

  test('small squares are not blown up', () {
    final decoded = img.decodeJpg(squareJpeg(png(300, 400)))!;
    expect((decoded.width, decoded.height), (300, 300));
  });

  test('crops the chosen area, clamped to the image', () {
    // The left (red) half only.
    final left = img.decodeJpg(
      squareJpeg(png(800, 400), area: (x: 0, y: 0, side: 400)),
    )!;
    expect((left.width, left.height), (400, 400));
    expect(left.getPixel(390, 200).r, greaterThan(200));
    // An area running off the right edge is pulled back inside.
    final right = img.decodeJpg(
      squareJpeg(png(800, 400), area: (x: 700, y: 50, side: 400)),
    )!;
    expect((right.width, right.height), (400, 400));
    expect(right.getPixel(5, 200).b, greaterThan(200));
  });

  test('the crop follows the image under the square', () {
    // An 800 × 400 photo shown 2× zoomed (1600 × 800 on screen) and moved
    // so the square (300 × 300 at 50, 50) covers its right half.
    const square = Rect.fromLTWH(50, 50, 300, 300);
    const image = Rect.fromLTWH(-750, 50, 1600, 800);
    final fraction = cropFraction(square, image)!;
    expect(areaOf(fraction, 800, 400), (x: 400, y: 0, side: 150));
    final right = img.decodeJpg(squareJpeg(png(800, 400), fraction: fraction))!;
    expect((right.width, right.height), (150, 150));
    expect(right.getPixel(75, 75).b, greaterThan(200));
    // Not moved yet: the centred square.
    expect(cropFraction(square, null), isNull);
  });

  test('bytes that are no image are rejected', () {
    expect(
      () => squareJpeg(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
