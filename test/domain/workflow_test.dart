import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Workflow', () {
    test('flows Beans → Grind → Brew → Taste → Grind', () {
      expect(Workflow.beans.next, Workflow.grind);
      expect(Workflow.grind.next, Workflow.brew);
      expect(Workflow.brew.next, Workflow.taste);
      expect(Workflow.taste.next, Workflow.grind);
    });

    test('numbers the tiles 1–4 in grid order', () {
      expect(Workflow.values.map((w) => w.number), [1, 2, 3, 4]);
    });
  });

  group('RoastLevel', () {
    test('has seven stops from extremely light to extremely dark', () {
      expect(RoastLevel.values, hasLength(7));
      expect(RoastLevel.values.first, RoastLevel.extremelyLight);
      expect(RoastLevel.values.last, RoastLevel.extremelyDark);
    });

    test('maps onto the cheat sheet bands in order', () {
      final bands = RoastLevel.values.map((r) => r.band.index).toList();
      expect(bands, orderedEquals([...bands]..sort()));
      expect(RoastLevel.medium.band, RoastBand.medium);
    });
  });
}
