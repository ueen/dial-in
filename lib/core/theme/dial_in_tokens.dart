import 'dart:ui' show lerpDouble;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:flutter/material.dart';

/// How much skeuomorphic realism is layered on top of the flat comic style.
///
/// The style lab offers all of them; [satin] is the owner's pick and the
/// default.
enum SurfaceDepth {
  /// The cheat sheet as-is: solid fills, ink outlines, hard offset shadows.
  flat,

  /// Flat fills with a soft sheen across the top and a small glint: the
  /// default ("flat with a little gloss").
  satin,

  /// Flat + soft top-to-bottom shading and a crisp comic highlight.
  glossy,

  /// Glossy + an inner bevel line and halftone dots in the lower shade.
  rich,
}

/// Design tokens that Material's [ThemeData] has no slot for.
@immutable
class DialInTokens extends ThemeExtension<DialInTokens> {
  const DialInTokens({
    required this.ink,
    required this.paper,
    required this.outlineWidth,
    required this.radius,
    required this.shadowOffset,
    required this.depth,
  });

  static const light = DialInTokens(
    ink: DialInColors.ink,
    paper: DialInColors.cream,
    outlineWidth: 2,
    radius: 14,
    shadowOffset: Offset(4, 4),
    depth: SurfaceDepth.satin,
  );

  /// Outline and hard-shadow colour.
  final Color ink;

  /// Page background.
  final Color paper;

  final double outlineWidth;
  final double radius;

  /// Offset of the hard (blur-free) drop shadow.
  final Offset shadowOffset;

  final SurfaceDepth depth;

  static DialInTokens of(BuildContext context) =>
      Theme.of(context).extension<DialInTokens>() ?? light;

  @override
  DialInTokens copyWith({
    Color? ink,
    Color? paper,
    double? outlineWidth,
    double? radius,
    Offset? shadowOffset,
    SurfaceDepth? depth,
  }) => DialInTokens(
    ink: ink ?? this.ink,
    paper: paper ?? this.paper,
    outlineWidth: outlineWidth ?? this.outlineWidth,
    radius: radius ?? this.radius,
    shadowOffset: shadowOffset ?? this.shadowOffset,
    depth: depth ?? this.depth,
  );

  @override
  DialInTokens lerp(covariant DialInTokens? other, double t) {
    if (other == null) return this;
    return DialInTokens(
      ink: Color.lerp(ink, other.ink, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      outlineWidth: lerpDouble(outlineWidth, other.outlineWidth, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      shadowOffset: Offset.lerp(shadowOffset, other.shadowOffset, t)!,
      depth: t < 0.5 ? depth : other.depth,
    );
  }
}
