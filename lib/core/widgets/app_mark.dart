import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:flutter/material.dart';

/// The Dial In mark: the round cup on a slightly tilted yellow tile, as on
/// the app icon.
class AppMark extends StatelessWidget {
  const AppMark({this.size = 54, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -5 * math.pi / 180,
      child: SizedBox.square(
        dimension: size,
        child: ChunkySurface(
          color: DialInColors.yellow,
          radius: size * 0.26,
          shadowOffset: const Offset(3, 3),
          padding: EdgeInsets.all(size * 0.06),
          child: const ComicIcon(ComicIconKind.cup, size: double.infinity),
        ),
      ),
    );
  }
}
