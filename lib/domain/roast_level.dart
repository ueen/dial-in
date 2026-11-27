/// The cheat sheet's coarse bands, which drive recipe defaults.
enum RoastBand { light, medium, dark }

/// The seven stops on the roast spectrum, extremely light → extremely dark.
enum RoastLevel {
  extremelyLight(RoastBand.light),
  light(RoastBand.light),
  mediumLight(RoastBand.light),
  medium(RoastBand.medium),
  mediumDark(RoastBand.dark),
  dark(RoastBand.dark),
  extremelyDark(RoastBand.dark)
  ;

  const RoastLevel(this.band);

  final RoastBand band;
}
