import 'package:flutter/painting.dart';

/// Brand palette, taken from the owner's "Espresso Taste Fix Cheat Sheet".
abstract final class DialInColors {
  static const cream = Color(0xFFFFF8EC);
  static const ink = Color(0xFF1D1A17);
  static const yellow = Color(0xFFFFD25E);

  /// The cheat sheet's "sour" green. Like [bitter], it is a taste colour:
  /// keep it for Taste & Fix, and use yellow, orange or the browns for
  /// everything else.
  static const lime = Color(0xFFC8E35A);

  static const orange = Color(0xFFFF7A1A);

  /// Coffee browns, light → dark.
  static const latte = Color(0xFFD6A56A);
  static const caramel = Color(0xFF8A5A36);
  static const roast = Color(0xFF8C5524);
  static const espresso = Color(0xFF4A2C20);

  /// Filter coffee: amber, between the grinder's yellow and the marker's
  /// orange, clear of the espresso roast browns on the grind wheel. Not in
  /// the cheat sheet, which is espresso only.
  static const filter = Color(0xFFF5A623);

  /// Water itself: the pour in the filter guide, Drained, a fast drawdown.
  static const water = Color(0xFF7CC6E8);

  /// The cheat sheet's "bitter" green-grey: a taste colour, see [lime].
  static const bitter = Color(0xFF5D6B56);

  /// The cheat sheet's bean-age bands: degassing a pale sour lime, ideal
  /// roast brown (cream text), fading a pale grey.
  static const freshResting = Color(0xFFF0F7CF);
  static const freshFading = Color(0xFFE6E2DB);

  static const error = Color(0xFFD64545);

  /// C4 symbol tones: china, its shade, and the dial's cream face.
  static const cup = Color(0xFFFFF6E6);
  static const cupShade = Color(0xFFECD3AB);
  static const dialFace = Color(0xFFF4E2C4);

  /// C4 Home tiles: the cream label band, the Beans and Taste tile fills.
  static const paper = Color(0xFFFFFCF5);
  static const sand = Color(0xFFECCA96);
  static const apricot = Color(0xFFFF9A4D);

  /// Metal tones for brushed-aluminium surfaces (grinder dial, rims).
  static const metalLight = Color(0xFFF2F0EC);
  static const metalMid = Color(0xFFC9C5BE);
  static const metalDark = Color(0xFF8F8A83);
}
