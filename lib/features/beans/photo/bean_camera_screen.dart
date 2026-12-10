import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/services/live_camera.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/features/beans/photo/bean_photo_flow.dart';
import 'package:dial_in/features/beans/photo/square_jpeg.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The bean photo screen: a full-screen camera with the square already on
/// it, then the shot (or a gallery photo) frozen under the same square to
/// drag and pinch. Returns the stored square JPEG, or `null` when closed.
Future<Uint8List?> showBeanCamera(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const BeanCameraScreen(),
      ),
    );

class BeanCameraScreen extends ConsumerStatefulWidget {
  const BeanCameraScreen({super.key});

  @override
  ConsumerState<BeanCameraScreen> createState() => _BeanCameraScreenState();
}

enum _Live { opening, ready, unavailable }

class _BeanCameraScreenState extends ConsumerState<BeanCameraScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  LiveCamera? _camera;
  _Live _live = _Live.opening;

  /// The shot or gallery photo being framed, decoded once (upright).
  ui.Image? _still;
  Uint8List? _stillBytes;
  final _view = TransformationController();
  late final _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  Animation<Matrix4>? _settleTo;
  bool _busy = false;

  /// The screen's size and the square on it, from the last layout.
  Size _viewport = Size.zero;
  Rect _frame = Rect.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settle.addListener(() {
      final to = _settleTo;
      if (to != null) _view.value = to.value;
    });
    unawaited(_openCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.close());
    _still?.dispose();
    _settle.dispose();
    _view.dispose();
    super.dispose();
  }

  // The camera is let go while the app is away and taken again on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_still != null) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_closeCamera());
    } else if (state == AppLifecycleState.resumed && _camera == null) {
      unawaited(_openCamera());
    }
  }

  Future<void> _openCamera() async {
    final camera = ref.read(liveCameraProvider)();
    _camera = camera;
    if (mounted) setState(() => _live = _Live.opening);
    try {
      await camera.open();
      if (!mounted || _camera != camera) return;
      setState(() => _live = _Live.ready);
    } on PhotoUnavailable {
      if (mounted && _camera == camera) {
        setState(() => _live = _Live.unavailable);
      }
    }
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    if (mounted && _live == _Live.ready) setState(() => _live = _Live.opening);
    await camera?.close();
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _frameStill(await camera.shoot());
    } on PhotoUnavailable {
      _failed();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final Uint8List? picked;
    try {
      picked = await ref.read(photoPickerProvider).pickFromGallery();
    } on PhotoUnavailable {
      messenger.showSnackBar(SnackBar(content: Text(l10n.beanPhotoFailed)));
      return;
    }
    if (picked == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await _frameStill(picked);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Shows [bytes] under the square, filling the screen like the preview
  /// did, so the shot lands where it was framed.
  Future<void> _frameStill(Uint8List bytes) async {
    final ui.Image image;
    try {
      image = await decodeImageFromList(bytes);
    } on Object {
      _failed();
      return;
    }
    if (!mounted) {
      image.dispose();
      return;
    }
    await _closeCamera();
    final cover = _coverScale(image);
    _still?.dispose();
    setState(() {
      _still = image;
      _stillBytes = bytes;
      _view.value = Matrix4.identity()
        ..translateByDouble(
          (_viewport.width - image.width * cover) / 2,
          (_viewport.height - image.height * cover) / 2,
          0,
          1,
        );
    });
  }

  void _failed() {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.beanPhotoFailed)));
  }

  Future<void> _retake() async {
    _still?.dispose();
    setState(() {
      _still = null;
      _stillBytes = null;
    });
    await _openCamera();
  }

  Future<void> _use() async {
    final image = _still;
    final bytes = _stillBytes;
    if (image == null || bytes == null) return;
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final fraction = cropFraction(_frame, _shownRect(image));
      final jpeg = await ref.read(cutPhotoProvider)(bytes, fraction);
      if (mounted) navigator.pop(jpeg);
    } on FormatException {
      _failed();
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Scale at which [image] covers the screen (what the preview shows).
  double _coverScale(ui.Image image) => math.max(
    _viewport.width / image.width,
    _viewport.height / image.height,
  );

  /// Where [image] sits on screen now.
  Rect _shownRect(ui.Image image) {
    final m = _view.value;
    final t = m.getTranslation();
    final s = m.getMaxScaleOnAxis() * _coverScale(image);
    return Rect.fromLTWH(t.x, t.y, image.width * s, image.height * s);
  }

  /// After a drag or pinch, slides the photo back so it covers the square.
  void _keepFrameCovered(ScaleEndDetails _) {
    final image = _still;
    if (image == null) return;
    final shown = _shownRect(image);
    final dx = shown.left > _frame.left
        ? _frame.left - shown.left
        : shown.right < _frame.right
        ? _frame.right - shown.right
        : 0.0;
    final dy = shown.top > _frame.top
        ? _frame.top - shown.top
        : shown.bottom < _frame.bottom
        ? _frame.bottom - shown.bottom
        : 0.0;
    if (dx == 0 && dy == 0) return;
    final from = _view.value.clone();
    final to = from.clone()..leftTranslateByDouble(dx, dy, 0, 1);
    _settleTo = Matrix4Tween(
      begin: from,
      end: to,
    ).animate(CurvedAnimation(parent: _settle, curve: Curves.easeOut));
    unawaited(_settle.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final still = _still;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: DialInColors.ink,
        body: LayoutBuilder(
          builder: (context, constraints) {
            _viewport = constraints.biggest;
            _frame = frameRect(_viewport);
            return Stack(
              fit: StackFit.expand,
              children: [
                if (still != null) _stillView(still) else _liveView(),
                IgnorePointer(child: CustomPaint(painter: _Mask(_frame))),
                if (still == null && _live == _Live.unavailable)
                  Positioned.fromRect(
                    rect: _frame,
                    child: _NoCamera(text: l10n.beanPhotoUnavailable),
                  ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            RoundIconButton(
                              icon: Icons.close_rounded,
                              label: MaterialLocalizations.of(
                                context,
                              ).closeButtonTooltip,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            if (still != null) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.cropHint,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: DialInColors.cream),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Spacer(),
                        if (still == null)
                          _liveControls()
                        else
                          _stillControls(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _liveView() {
    final camera = _camera;
    if (camera == null || _live != _Live.ready) {
      return _live == _Live.opening
          ? const Center(
              child: CircularProgressIndicator(color: DialInColors.yellow),
            )
          : const SizedBox.shrink();
    }
    // Fill the screen like a phone camera; the square sits on top.
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: 1000 * camera.aspectRatio,
        height: 1000,
        child: camera.preview(),
      ),
    );
  }

  Widget _stillView(ui.Image image) {
    final cover = _coverScale(image);
    final shorter = math.min(image.width, image.height) * cover;
    return InteractiveViewer(
      transformationController: _view,
      constrained: false,
      // Zoom out until the photo's short side just fills the square.
      minScale: math.min(1, _frame.width / shorter),
      maxScale: 8,
      boundaryMargin: const EdgeInsets.all(double.infinity),
      onInteractionStart: (_) => _settle.stop(),
      onInteractionEnd: _keepFrameCovered,
      child: SizedBox(
        width: image.width * cover,
        height: image.height * cover,
        child: RawImage(image: image, fit: BoxFit.fill),
      ),
    );
  }

  Widget _liveControls() {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        RoundIconButton(
          icon: Icons.photo_library_rounded,
          label: l10n.beanPhotoGallery,
          size: 52,
          onPressed: _busy ? null : () => unawaited(_pickFromGallery()),
        ),
        RoundIconButton(
          icon: Icons.photo_camera_rounded,
          label: l10n.cameraShutter,
          size: 84,
          onPressed: _live == _Live.ready && !_busy
              ? () => unawaited(_shoot())
              : null,
        ),
        // Keeps the shutter centred.
        const SizedBox.square(dimension: 52),
      ],
    );
  }

  Widget _stillControls() {
    final l10n = context.l10n;
    return Row(
      children: [
        RoundIconButton(
          icon: Icons.replay_rounded,
          label: l10n.cameraRetake,
          size: 52,
          onPressed: _busy ? null : () => unawaited(_retake()),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ChunkyButton(
            label: l10n.cropUse,
            leading: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: DialInColors.ink,
                    ),
                  )
                : const Icon(Icons.check_rounded),
            size: ChunkyButtonSize.large,
            expand: true,
            onPressed: _busy ? null : () => unawaited(_use()),
          ),
        ),
      ],
    );
  }
}

/// The square on a screen of [size]: nearly full width, a little above the
/// middle so the buttons below have room.
@visibleForTesting
Rect frameRect(Size size) {
  final side = math
      .max(
        0,
        math.min(size.width - 48, size.height * 0.55),
      )
      .toDouble();
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height * 0.45),
    width: side,
    height: side,
  );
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

/// Darkens everything but the square and outlines it.
class _Mask extends CustomPainter {
  const _Mask(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(frame, const Radius.circular(14));
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addRRect(hole),
        Paint()..color = DialInColors.ink.withValues(alpha: 0.6),
      )
      ..drawRRect(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = DialInColors.cream,
      );
  }

  @override
  bool shouldRepaint(_Mask old) => old.frame != frame;
}

class _NoCamera extends StatelessWidget {
  const _NoCamera({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.no_photography_rounded,
          size: 48,
          color: DialInColors.cream,
        ),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: DialInColors.cream),
        ),
      ],
    ),
  );
}
