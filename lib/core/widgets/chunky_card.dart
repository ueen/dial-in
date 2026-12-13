import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

/// A 14 px card with an ink outline and a hard shadow. Tappable when
/// [onTap] is set (then it squishes like a button).
class ChunkyCard extends StatelessWidget {
  const ChunkyCard({
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.semanticLabel,
    this.band,
    this.fadeTo,
    this.swashBlur = 0,
    super.key,
  });

  final Widget child;

  /// Defaults to the lightest surface container (near white on cream).
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  /// See [ChunkySurface.band].
  final (double, Color)? band;

  /// See [ChunkySurface.fadeTo].
  final Color? fadeTo;

  /// See [ChunkySurface.swashBlur].
  final double swashBlur;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? Theme.of(context).colorScheme.surfaceContainerLowest;
    if (onTap == null) {
      return ChunkySurface(
        color: fill,
        padding: padding,
        band: band,
        fadeTo: fadeTo,
        swashBlur: swashBlur,
        child: child,
      );
    }
    return Pressable(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) => ChunkySurface(
        color: fill,
        pressed: pressed,
        padding: padding,
        band: band,
        fadeTo: fadeTo,
        swashBlur: swashBlur,
        child: child,
      ),
    );
  }
}
