import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The owner's reference grinder: 0–9, 3 steps per number.
  const hand = GrinderScale(maxTurns: 3);

  group('GrinderScale ranges', () {
    test('clicks per turn = numbers × steps', () {
      expect(hand.numbersPerTurn, 10);
      expect(hand.clicksPerTurn, 30);
      expect(hand.minClicks, -90);
      expect(hand.maxClicks, 89);
    });

    test('every dial turns below zero, five turns each way by default', () {
      const s = GrinderScale();
      expect(s.minClicks, -150);
      expect(s.maxClicks, 149);
      const two = GrinderScale(maxTurns: 2);
      expect(two.clamp(-99), -60);
      expect(two.clamp(99), 59);
      expect(two.contains(59), isTrue);
      expect(two.contains(60), isFalse);
    });
  });

  group('reading positive settings', () {
    test('sub-steps run .0 .1 .2, then the next number', () {
      expect(hand.format(0), '0.0');
      expect(hand.format(1), '0.1');
      expect(hand.format(2), '0.2');
      expect(hand.format(3), '1.0');
      expect(hand.format(7), '2.1');
      expect(hand.format(29), '9.2');
    });

    test('after 9.2 the dial wraps; completed turns go in brackets', () {
      expect(hand.format(30), '(1) 0.0');
      expect(hand.format(37), '(1) 2.1');
      expect(hand.format(89), '(2) 9.2');
    });

    test('a grinder without sub-steps shows whole numbers', () {
      const s = GrinderScale(firstNumber: 1, lastNumber: 40, stepsPerNumber: 1);
      expect(s.format(0), '1');
      expect(s.format(39), '40');
      expect(s.read(39), const GrindReading(major: 40, minor: 0));
    });

    test('scales that do not start at zero', () {
      const s = GrinderScale(firstNumber: 1, lastNumber: 5, maxTurns: 2);
      expect(s.format(0), '1.0');
      expect(s.format(14), '5.2');
      expect(s.format(15), '(1) 1.0');
    });
  });

  group('reading negative settings', () {
    test('one click below zero reads −9.2', () {
      expect(hand.format(-1), '−9.2');
      expect(hand.format(-2), '−9.1');
      expect(hand.format(-3), '−9.0');
      expect(hand.format(-29), '−0.1');
    });

    test('completed turns below zero go in brackets', () {
      expect(hand.format(-30), '−(1) 0.0');
      expect(hand.format(-31), '−(1) 9.2');
      expect(hand.format(-61), '−(2) 9.2');
      expect(hand.format(-90), '−(3) 0.0');
    });

    test('negative reading fields', () {
      expect(
        hand.read(-31),
        const GrindReading(major: 9, minor: 2, turn: 1, negative: true),
      );
    });
  });

  group('clicks ⇄ reading round trip', () {
    const scales = [
      hand,
      GrinderScale(maxTurns: 2),
      GrinderScale(lastNumber: 50, stepsPerNumber: 2),
      GrinderScale(firstNumber: 1, lastNumber: 40, stepsPerNumber: 1),
      GrinderScale(
        firstNumber: 1,
        lastNumber: 6,
        stepsPerNumber: 5,
        maxTurns: 4,
      ),
      GrinderScale(lastNumber: 0, stepsPerNumber: 7),
    ];
    for (final s in scales) {
      test('$s', () {
        for (var c = s.minClicks; c <= s.maxClicks; c++) {
          expect(s.clicksOf(s.read(c)), c, reason: 'clicks $c');
        }
      });
    }

    test('every reading in range is unique', () {
      final seen = <String>{};
      for (var c = hand.minClicks; c <= hand.maxClicks; c++) {
        expect(seen.add(hand.format(c)), isTrue, reason: hand.format(c));
      }
    });
  });
}
