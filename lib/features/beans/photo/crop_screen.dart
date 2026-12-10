import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/features/beans/photo/square_jpeg.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Lets the user move and zoom [image] under a fixed square, then returns
/// the stored bean photo (720 px JPEG), or `null` when cancelled.
Future<Uint8List?> showCropScreen(BuildContext context, Uint8List image) =>
    Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CropScreen(image: image),
      ),
    );

/// crop_your_image draws the gestures; the pixels are cut by
/// [squareJpeg], so a big photo is decoded and encoded only once.
///
/// The square stays put and the image moves under it. crop_your_image
/// reports a pan or zoom only through `onImageMoved` (`onMoved` fires for
/// the square alone), so both rects are tracked here and the cut is where
/// the square sits on the image.
class CropScreen extends StatefulWidget {
  const CropScreen({required this.image, super.key});

  final Uint8List image;

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  /// The fixed square and the image, both in the crop view's coordinates.
  Rect? _square;
  Rect? _image;
  bool _ready = false;
  bool _busy = false;

  Future<void> _use() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final jpeg = await squareJpegAsync(
        widget.image,
        fraction: cropFraction(_square, _image),
      );
      if (mounted) navigator.pop(jpeg);
    } on FormatException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.beanPhotoFailed)));
      if (mounted) navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cropTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.cropHint,
                    style: text.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ChunkySurface(
                      color: DialInColors.ink,
                      radius: 14,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Crop(
                          image: widget.image,
                          aspectRatio: 1,
                          interactive: true,
                          fixCropRect: true,
                          radius: 14,
                          baseColor: DialInColors.ink,
                          maskColor: DialInColors.ink.withValues(alpha: 0.6),
                          initialRectBuilder:
                              InitialRectBuilder.withSizeAndRatio(
                                size: 0.9,
                                aspectRatio: 1,
                              ),
                          cornerDotBuilder: (_, _) => const SizedBox.shrink(),
                          progressIndicator: const CircularProgressIndicator(
                            color: DialInColors.yellow,
                          ),
                          onMoved: (square, _) => _square = square,
                          onImageMoved: (image) => _image = image,
                          onStatusChanged: (s) {
                            if (mounted) {
                              setState(() => _ready = s == CropStatus.ready);
                            }
                          },
                          // Cutting happens in [squareJpeg].
                          onCropped: (_) {},
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ChunkyButton(
                    label: l10n.cropUse,
                    leading: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: DialInColors.ink,
                            ),
                          )
                        : const Icon(Icons.crop_rounded),
                    size: ChunkyButtonSize.large,
                    expand: true,
                    onPressed: _ready && !_busy
                        ? () => unawaited(_use())
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where [square] sits on [image] (both on screen), as parts of the image;
/// `null` (the centred square) until both are known.
@visibleForTesting
PhotoFraction? cropFraction(Rect? square, Rect? image) {
  if (square == null || image == null || image.isEmpty) return null;
  final side = math.min(square.width, square.height);
  return (
    left: (square.left - image.left) / image.width,
    top: (square.top - image.top) / image.height,
    side: side / image.width,
  );
}
