import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter/painting.dart';

/// Bean colours along the roast spectrum, pale cinnamon → near black.
extension RoastColor on RoastLevel {
  Color get color => switch (this) {
    RoastLevel.extremelyLight => const Color(0xFFD9B27C),
    RoastLevel.light => const Color(0xFFC08A52),
    RoastLevel.mediumLight => const Color(0xFFA06A3A),
    RoastLevel.medium => const Color(0xFF8C5524),
    RoastLevel.mediumDark => const Color(0xFF6B3D1E),
    RoastLevel.dark => const Color(0xFF4A2C20),
    RoastLevel.extremelyDark => const Color(0xFF2A1C16),
  };
}
