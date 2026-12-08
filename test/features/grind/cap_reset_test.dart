import 'package:dial_in/features/grind/widgets/grind_panel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a turned wheel goes back to where it was', () {
    expect(
      capResetTarget(current: 30, openedAt: 28, history: const [20]),
      28,
    );
  });

  test('an unturned wheel goes to the newest other saved setting', () {
    expect(
      capResetTarget(current: 28, openedAt: 28, history: const [28, 24, 20]),
      24,
    );
  });

  test('nothing saved and nothing turned: nowhere to go', () {
    expect(capResetTarget(current: 28, openedAt: 28, history: const []), null);
    expect(
      capResetTarget(current: 28, openedAt: 28, history: const [28]),
      null,
    );
  });
}
