import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder_use.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var nextId = 1;
  List<GrindSetting> settings(int espresso, int filter) => [
    for (var i = 0; i < espresso + filter; i++)
      GrindSetting(
        id: nextId++,
        grinderId: 1,
        method: i < espresso ? BrewMethod.espresso : BrewMethod.filter,
        ticks: 40,
        savedAt: DateTime(2026, 12, 13),
        good: true,
      ),
  ];

  test('nothing to say before the first setting', () {
    expect(grinderUse(const []), isNull);
  });

  test('mostly one method from three in four', () {
    expect(grinderUse(settings(3, 1)), GrinderUse.espresso);
    expect(grinderUse(settings(1, 3)), GrinderUse.filter);
    expect(grinderUse(settings(5, 0)), GrinderUse.espresso);
  });

  test('both when neither leads clearly', () {
    expect(grinderUse(settings(2, 1)), GrinderUse.both);
    expect(grinderUse(settings(1, 1)), GrinderUse.both);
  });

  test('only the newest 40 count, so a change of job shows', () {
    // Newest first: 40 filter settings, then 100 old espresso ones.
    expect(
      grinderUse([...settings(0, 40), ...settings(100, 0)]),
      GrinderUse.filter,
    );
  });
}
