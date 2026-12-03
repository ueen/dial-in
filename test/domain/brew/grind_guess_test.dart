import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/grind_guess.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:flutter_test/flutter_test.dart';

Brew shot(int id, int doseDg, int ratioX10, int ticks) => Brew(
  id: id,
  beanId: 1,
  grinderId: 1,
  method: BrewMethod.espresso,
  grindTicks: ticks,
  recipe: EspressoRecipe(doseDg: doseDg, ratioX10: ratioX10),
  outcome: BrewOutcome.finished,
  brewedAt: DateTime(2026, 12, id),
);

void main() {
  const scale = GrinderScale(); // finer towards lower numbers
  const tpc = GrinderScale.ticksPerClick;

  test('no good shot, no guess', () {
    expect(
      guessGrind(scale: scale, goodShots: [], doseDg: 160, ratioX10: 20),
      isNull,
    );
  });

  test('the same recipe needs no guess', () {
    expect(
      guessGrind(
        scale: scale,
        goodShots: [shot(1, 170, 20, 7 * tpc)],
        doseDg: 170,
        ratioX10: 20,
      ),
      isNull,
    );
  });

  test('a single from a good double grinds finer (bed depth model)', () {
    // 17 g at 1:2 on 7 clicks → 9 g: gap × √(9/17) ≈ 0.73.
    final g = guessGrind(
      scale: scale,
      goodShots: [shot(1, 170, 20, 7 * tpc)],
      doseDg: 90,
      ratioX10: 20,
    )!;
    expect(g.basis, GuessBasis.model);
    expect(g.ticks, (7 * tpc * 0.7276).round());
    expect(g.ticks, lessThan(7 * tpc));
  });

  test('a longer ratio grinds a little coarser', () {
    final g = guessGrind(
      scale: scale,
      goodShots: [shot(1, 180, 20, 10 * tpc)],
      doseDg: 180,
      ratioX10: 30,
    )!;
    expect(g.ticks, greaterThan(10 * tpc));
    expect(g.ticks, lessThan(11.5 * tpc));
  });

  test('direction follows the grinder: higher is finer', () {
    const up = GrinderScale(higherIsFiner: true);
    final ref = up.ticksPerTurn - 7 * tpc; // 7 clicks from the fine end
    final g = guessGrind(
      scale: up,
      goodShots: [shot(1, 170, 20, ref)],
      doseDg: 90,
      ratioX10: 20,
    )!;
    expect(g.ticks, greaterThan(ref), reason: 'finer = higher here');
  });

  test('stepped grinders get a guess on a click', () {
    const stepped = GrinderScale(continuous: false);
    final g = guessGrind(
      scale: stepped,
      goodShots: [shot(1, 170, 20, 7 * tpc)],
      doseDg: 90,
      ratioX10: 20,
    )!;
    expect(g.ticks % tpc, 0);
  });

  test('two good doses fit a line through what this bean did', () {
    final g = guessGrind(
      scale: scale,
      goodShots: [shot(2, 180, 20, 8 * tpc), shot(1, 140, 20, 5 * tpc)],
      doseDg: 160,
      ratioX10: 20,
    )!;
    expect(g.basis, GuessBasis.learned);
    expect(g.reference.id, 2, reason: 'the newest shot is the reference');
    expect(g.ticks, inInclusiveRange(6 * tpc, 7 * tpc));
  });

  test('noisy data (bigger dose, finer grind) falls back to the model', () {
    final g = guessGrind(
      scale: scale,
      goodShots: [shot(2, 180, 20, 5 * tpc), shot(1, 140, 20, 8 * tpc)],
      doseDg: 160,
      ratioX10: 20,
    )!;
    expect(g.basis, GuessBasis.model);
  });

  test('at the fine end the model has nothing to scale', () {
    expect(
      guessGrind(
        scale: scale,
        goodShots: [shot(1, 170, 20, -3 * tpc)],
        doseDg: 90,
        ratioX10: 20,
      ),
      isNull,
    );
  });
}
