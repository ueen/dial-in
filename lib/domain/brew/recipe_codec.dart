import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';

/// Turns a filter recipe into a short, URL-safe payload and back, so it can
/// travel in a link, a QR code or a chat message without a backend
/// (CLAUDE.md §6.2, round 11).
///
/// The payload is JSON in Timer.Coffee's shape, zlib-compressed and in
/// base64url without padding:
///
/// ```json
/// {"v":2,"name":"…","brewing_method_id":"v60","coffee_amount":15,
///  "water_amount":250,"water_temp":93,"preparation":"…",
///  "steps":[{"description":"Pour (0.2 x <final_water_amount>)g","time":"10",
///            "to":50}]}
/// ```
///
/// Amounts are Timer.Coffee's placeholders, so the JSON reads in both apps;
/// `to` is ours (the water after the step, for the staircase). Pasted
/// Timer.Coffee JSON imports too, and so do the first links (v1: pours).
abstract final class RecipeCodec {
  static const version = 2;

  /// Finds a payload in a link (`dialin://r/…`, `…/#/r/…`, `…/r/…`) inside
  /// any text, or takes the text as the bare payload.
  static final _inLink = RegExp('(?:^|[/#])r/([A-Za-z0-9_-]{8,})');
  static final _bare = RegExp(r'^[A-Za-z0-9_-]{8,}$');

  /// Unzipped payloads larger than this are no recipe.
  static const int _maxJson = 64 * 1024;

  static String encode(FilterRecipe r) {
    final json = utf8.encode(jsonEncode(toJson(r)));
    final zipped = const ZLibEncoder().encodeBytes(json, level: 9);
    return base64Url.encode(zipped).replaceAll('=', '');
  }

  /// The recipe in [payload]; `null` when it isn't one.
  static FilterRecipe? decode(String payload) {
    try {
      final bytes = base64Url.decode(base64Url.normalize(payload.trim()));
      if (bytes.isEmpty) return null;
      // The first links were plain JSON; zlib starts with 0x78, never `{`.
      final json = bytes.first == 0x7B
          ? bytes
          : const ZLibDecoder().decodeBytes(
              bytes,
              verify: true,
              maxOutputSize: _maxJson,
            );
      return fromJson(jsonDecode(utf8.decode(json)));
    } on Object {
      return null;
    }
  }

  /// The recipe as JSON in Timer.Coffee's shape.
  static Map<String, Object?> toJson(FilterRecipe r) => {
    'v': version,
    if (r.name.isNotEmpty) 'name': r.name,
    'brewing_method_id': r.method,
    'coffee_amount': r.doseDg % 10 == 0 ? r.doseDg ~/ 10 : r.doseDg / 10,
    'water_amount': r.waterG,
    'water_temp': r.tempC,
    if (r.prep.isNotEmpty) 'preparation': toPlaceholders(r.prep),
    'steps': [
      for (final s in r.steps)
        {
          'description': toPlaceholders(s.text),
          'time': '${s.seconds}',
          if (s.toGrams != null) 'to': s.toGrams,
        },
    ],
  };

  /// A recipe from JSON: ours (v1, v2) or Timer.Coffee's, also a list of
  /// recipes (the first one counts). `null` when it isn't one.
  static FilterRecipe? fromJson(Object? json) {
    try {
      if (json is List && json.isNotEmpty) return fromJson(json.first);
      if (json is! Map<String, Object?>) return null;
      final v = json['v'];
      if (v == 1) return _fromV1(json);
      if (v is int && v > version) return null;
      return _fromTimerCoffee(json);
    } on Object {
      return null;
    }
  }

  static FilterRecipe _fromTimerCoffee(Map<String, Object?> json) {
    final coffee = _num(json['coffee_amount'])!;
    final water = _num(json['water_amount'])!.round();
    // Timer.Coffee's own records carry every language; English is read.
    final loc = _english(json['recipe_localization']);
    final name = (json['name'] ?? loc?['name'] ?? '') as String;
    final grind = (loc?['grind_size'] as String?)?.trim() ?? '';
    final rawSteps = [
      for (final s in json['steps']! as List<Object?>)
        if (s is Map<String, Object?> && _isEnglish(s)) s,
    ];
    if (rawSteps.any((s) => s['step_order'] != null)) {
      rawSteps.sort(
        (a, b) => _num(a['step_order'])!.compareTo(_num(b['step_order'])!),
      );
    }
    var prep = json['preparation'] as String? ?? '';
    // Timer.Coffee keeps the preparation as a first step of 0 s.
    if (!json.containsKey('preparation') &&
        rawSteps.isNotEmpty &&
        _seconds(rawSteps.first['time']) == 0) {
      prep = rawSteps.removeAt(0)['description']! as String;
    }
    prep = fromPlaceholders(prep);
    if (grind.isNotEmpty) {
      prep = '${grind[0].toUpperCase()}${grind.substring(1)} grind. $prep';
    }
    final steps = [
      for (final s in rawSteps)
        RecipeStep(
          fromPlaceholders(s['description']! as String),
          _seconds(s['time']),
          toGrams: _num(s['to'])?.round(),
        ),
    ];
    final doseDg = (coffee * 10).round();
    return FilterRecipe(
      name: name.trim(),
      method: BrewMethods.keyOf(
        (json['brewing_method_id'] ?? json['method'] ?? 'v60') as String,
      ),
      doseDg: doseDg,
      waterG: water,
      tempC: (_num(json['water_temp']) ?? 93).round(),
      prep: prep.trim(),
      steps: steps.any((s) => s.pours)
          ? steps
          : inferPours(steps, doseDg: doseDg, waterG: water),
    );
  }

  /// The first links: pours at a time, up to a total, or an action.
  static FilterRecipe _fromV1(Map<String, Object?> json) {
    final pours = [
      for (final p in json['p']! as List<Object?>) p! as List<Object?>,
    ];
    final dose = json['d']! as int;
    final water =
        json['w'] as int? ?? (dose * (json['r']! as int) / 100).round();
    final last = pours.isEmpty ? 0 : pours.last[0]! as int;
    final finish = json['e'] as int? ?? last + 60;
    final steps = <RecipeStep>[];
    final first = pours.isEmpty ? finish : pours.first[0]! as int;
    if (first > 0) steps.add(RecipeStep('Wait', first));
    for (var i = 0; i < pours.length; i++) {
      final p = pours[i];
      final at = p[0]! as int;
      final end = i + 1 < pours.length ? pours[i + 1][0]! as int : finish;
      final kind = p.length > 2 ? p[2]! as String : 'pour';
      final note = p.length > 3 ? p[3] as String? : null;
      final what = _v1Kinds[kind] ?? 'Pour';
      steps.add(
        RecipeStep(
          note == null ? what : '$what. $note',
          end - at,
          toGrams: kind == 'pour' || kind == 'bloom' ? p[1]! as int : null,
        ),
      );
    }
    return FilterRecipe(
      name: (json['n'] as String?) ?? '',
      method: BrewMethods.keyOf(switch (json['m']) {
        'aeroPress' => 'aeropress',
        'switchValve' => 'switch',
        'other' || null => 'v60',
        final m => m as String,
      }),
      doseDg: dose,
      waterG: water,
      tempC: json['t']! as int,
      steps: steps,
    );
  }

  static const _v1Kinds = {
    'bloom': 'Bloom',
    'pour': 'Pour',
    'stir': 'Stir',
    'swirl': 'Swirl',
    'release': 'Open the valve',
    'press': 'Press',
  };

  static Map<String, Object?>? _english(Object? localizations) {
    if (localizations is! List) return null;
    final all = localizations.whereType<Map<String, Object?>>().toList();
    return all.where(_isEnglish).firstOrNull ?? all.firstOrNull;
  }

  static bool _isEnglish(Map<String, Object?> m) =>
      m['locale'] == null || m['locale'] == 'en';

  static num? _num(Object? v) => switch (v) {
    final num n => n,
    final String s => num.tryParse(s.trim()),
    _ => null,
  };

  static int _seconds(Object? v) => _num(v)?.round() ?? 0;

  static final _tcAmount = RegExp(
    r'\(\s*(\d+(?:\.\d+)?)\s*x\s*<final_(water|coffee)_amount>\s*\)',
  );
  static final _tcBare = RegExp('<final_(water|coffee)_amount>');
  static final _token = RegExp(r'\{(?:(\d+(?:\.\d+)?) )?(water|coffee)\}');

  /// Timer.Coffee's amounts to ours:
  /// `(0.6 x <final_water_amount>)` → `{0.6 water}`.
  static String fromPlaceholders(String text) => text
      .replaceAllMapped(_tcAmount, (m) {
        final k = _number(double.parse(m[1]!));
        return k == '1' ? '{${m[2]}}' : '{$k ${m[2]}}';
      })
      .replaceAllMapped(_tcBare, (m) => '{${m[1]}}')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Ours to Timer.Coffee's: `{0.6 water}` → `(0.6 x <final_water_amount>)`.
  static String toPlaceholders(String text) =>
      text.replaceAllMapped(_token, (m) {
        final what = '<final_${m[2]}_amount>';
        return m[1] == null ? what : '(${m[1]} x $what)';
      });

  static String _number(double k) =>
      k == k.roundToDouble() ? '${k.round()}' : '$k';

  static final _pours = RegExp(r'\b(pour|pre-wet|add|bloom|fill|top up)');
  static final _ice = RegExp(r'\bice\b');
  static final _upTo = RegExp(
    r'\bup to\b|\buntill?\b|\btill\b|\breach|\btotal\b|\bcomplete\b',
  );
  static final _more = RegExp(r'\bagain\b|\bremaining\b');

  /// The water after each step, read from its text when nobody said: a
  /// step that pours (`Pour {0.2 water}g`) adds its last amount, or fills
  /// up to it (`… up to {0.6 water}g`). Ice is not poured water.
  static List<RecipeStep> inferPours(
    List<RecipeStep> steps, {
    required int doseDg,
    required int waterG,
  }) {
    var poured = 0;
    return [
      for (final s in steps)
        () {
          final low = s.text.toLowerCase();
          final found = _token.allMatches(s.text).lastOrNull;
          if (found == null || !_pours.hasMatch(low) || _ice.hasMatch(low)) {
            return s;
          }
          final k = double.tryParse(found[1] ?? '') ?? 1;
          var grams = k * (found[2] == 'water' ? waterG : doseDg / 10);
          if (_more.hasMatch(low) || !_upTo.hasMatch(low)) grams += poured;
          final to = grams.round().clamp(poured, waterG);
          poured = to;
          return s.copyWith(toGrams: () => to);
        }(),
    ];
  }

  /// The payload in a shared link or message, or [text] itself if it is a
  /// bare payload; `null` when there is none.
  static String? payloadIn(String text) {
    final trimmed = text.trim();
    final link = _inLink.firstMatch(trimmed);
    if (link != null) return link.group(1);
    return _bare.hasMatch(trimmed) ? trimmed : null;
  }

  /// The recipe in a shared link, message, bare payload or pasted JSON
  /// (ours or Timer.Coffee's).
  static FilterRecipe? parse(String text) {
    final payload = payloadIn(text);
    if (payload != null) return decode(payload);
    final start = text.indexOf(RegExp(r'[\[{]'));
    if (start < 0) return null;
    try {
      return fromJson(jsonDecode(text.substring(start).trim()));
    } on FormatException {
      return null;
    }
  }

  /// A link to [recipe] under [base], e.g. `dialin://r/` or
  /// `https://example.com/#/r/`.
  static String link(FilterRecipe recipe, String base) =>
      '$base${encode(recipe)}';
}
