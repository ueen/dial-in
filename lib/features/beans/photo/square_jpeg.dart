import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Side of the stored bean photo in pixels: sharp on a phone-wide card,
/// ~60–120 KB as JPEG (ADR 0008).
const int beanPhotoSize = 720;

/// A square in image pixels (after EXIF orientation is applied).
typedef PhotoArea = ({int x, int y, int side});

/// A square as parts of the upright image: `left` and `side` of its width,
/// `top` of its height. The crop screen knows only where the image sits on
/// screen, not its pixel size, so it hands over this.
typedef PhotoFraction = ({double left, double top, double side});

/// [fraction] in pixels of an upright image of [width] × [height].
PhotoArea areaOf(PhotoFraction fraction, int width, int height) => (
  x: (fraction.left * width).round(),
  y: (fraction.top * height).round(),
  side: (fraction.side * width).round(),
);

/// Turns any image into the stored bean photo: the square [area] or
/// [fraction] (or the centred square without one) of at most [size] px,
/// JPEG, upright (EXIF orientation is applied). One decode and one
/// encode, so it stays quick on web where it runs on the UI thread.
/// Throws [FormatException] for bytes that aren't an image.
Uint8List squareJpeg(
  Uint8List bytes, {
  PhotoArea? area,
  PhotoFraction? fraction,
  int size = beanPhotoSize,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Not an image');
  final upright = img.bakeOrientation(decoded);
  if (fraction != null) {
    area ??= areaOf(fraction, upright.width, upright.height);
  }
  final maxSide = math.min(upright.width, upright.height);
  final side = (area?.side ?? maxSide).clamp(1, maxSide);
  final x = (area?.x ?? (upright.width - side) ~/ 2).clamp(
    0,
    upright.width - side,
  );
  final y = (area?.y ?? (upright.height - side) ~/ 2).clamp(
    0,
    upright.height - side,
  );
  final square = img.copyCrop(upright, x: x, y: y, width: side, height: side);
  final out = side > size
      ? img.copyResize(
          square,
          width: size,
          height: size,
          interpolation: img.Interpolation.average,
        )
      : square;
  return img.encodeJpg(out, quality: 85);
}

Uint8List _squareJpeg((Uint8List, PhotoFraction?) job) =>
    squareJpeg(job.$1, fraction: job.$2);

/// [squareJpeg] off the UI thread (on web it runs inline).
Future<Uint8List> squareJpegAsync(
  Uint8List bytes, {
  PhotoFraction? fraction,
}) => compute(_squareJpeg, (bytes, fraction));
