import 'package:flutter/painting.dart';

/// Brand palette, taken from the owner's "Espresso Taste Fix Cheat Sheet".
abstract final class DialInColors {
  static const cream = Color(0xFFFFF8EC);
  static const ink = Color(0xFF1D1A17);
  static const yellow = Color(0xFFFFD25E);
  static const lime = Color(0xFFC8E35A);
  static const orange = Color(0xFFFF7A1A);

  /// Coffee browns, light → dark.
  static const latte = Color(0xFFD6A56A);
  static const caramel = Color(0xFF8A5A36);
  static const roast = Color(0xFF8C5524);
  static const espresso = Color(0xFF4A2C20);

  /// The "bitter" green-grey from the cheat sheet.
  static const bitter = Color(0xFF5D6B56);

  static const error = Color(0xFFD64545);

  /// Metal tones for brushed-aluminium surfaces (grinder dial, rims).
  static const metalLight = Color(0xFFF2F0EC);
  static const metalMid = Color(0xFFC9C5BE);
  static const metalDark = Color(0xFF8F8A83);
}
