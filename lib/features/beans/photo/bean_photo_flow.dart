import 'dart:typed_data';

import 'package:dial_in/features/beans/photo/square_jpeg.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bean_photo_flow.g.dart';

/// Cuts [fraction] of an image into the stored square JPEG. Runs in an
/// isolate in the app; tests swap it (isolates never finish under fake
/// async).
typedef CutPhoto =
    Future<Uint8List> Function(Uint8List image, PhotoFraction? fraction);

@Riverpod(keepAlive: true)
CutPhoto cutPhoto(Ref ref) =>
    (image, fraction) => squareJpegAsync(image, fraction: fraction);
