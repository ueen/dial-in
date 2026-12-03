/// What every recipe has: how much coffee goes in, the brew ratio and how
/// much comes out (espresso yield) or goes in as water (filter).
///
/// In tenths, like the UI shows them: `doseDg` decigrams, `ratioX10` the
/// ratio × 10, `yieldDg` decigrams. Filter recipes work the ratio out from
/// coffee and water.
abstract interface class BrewRecipe {
  int get doseDg;
  int get ratioX10;
  int get yieldDg;
}
