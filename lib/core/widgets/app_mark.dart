import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/dial_cup_logo.dart';
import 'package:flutter/material.dart';

/// The Dial In mark: the dial-cup logo, standing straight, on a yellow tile
/// as on the app icon.
class AppMark extends StatelessWidget {
  const AppMark({this.size = 54, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ChunkySurface(
        color: DialInColors.yellow,
        radius: size * 0.26,
        shadowOffset: const Offset(3, 3),
        padding: EdgeInsets.all(size * 0.04),
        child: const DialCupLogo(size: double.infinity),
      ),
    );
  }
}
