import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/features/brew/widgets/brew_history.dart';
import 'package:flutter_test/flutter_test.dart';

Brew brew(int id, int hour) => Brew(
  id: id,
  method: BrewMethod.espresso,
  recipe: EspressoRecipe(doseDg: 160, ratioX10: 20),
  brewedAt: DateTime(2026, 12, 9, hour),
);

TasteRound round(int id, int hour, {int? brewId}) => TasteRound(
  id: id,
  brewId: brewId,
  method: BrewMethod.espresso,
  taste: const CupTaste(Extraction.sour, Strength.medium),
  action: FixAction.grindFiner,
  tastedAt: DateTime(2026, 12, 9, hour, 30),
);

void main() {
  test('rounds go under their brew, oldest first', () {
    final entries = historyEntries(
      [brew(2, 10), brew(1, 8)],
      [round(3, 10, brewId: 2), round(2, 9, brewId: 1), round(1, 8, brewId: 1)],
    );
    expect(entries, hasLength(2));
    final newest = entries.first;
    expect(newest.brew.id, 2);
    expect(newest.rounds.map((r) => r.id), [3]);
    expect(entries.last.rounds.map((r) => r.id), [1, 2]);
  });

  test('rounds without a listed brew are not shown', () {
    final entries = historyEntries(
      [brew(2, 10), brew(1, 8)],
      [round(9, 11), round(8, 9, brewId: 99), round(7, 6)],
    );
    expect([for (final e in entries) e.brew.id], [2, 1]);
    expect(entries.every((e) => e.rounds.isEmpty), isTrue);
  });

  test('no brews, no entries', () {
    expect(historyEntries([], [round(1, 6), round(2, 5)]), isEmpty);
  });
}
