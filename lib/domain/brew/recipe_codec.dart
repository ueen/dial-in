import 'dart:convert';

import 'package:dial_in/domain/brew/filter_recipe.dart';

/// Turns a filter recipe into a short, URL-safe payload and back, so it can
/// travel in a link, a QR code or a chat message without a backend
/// (CLAUDE.md §6.2).
///
/// The payload is compact JSON in base64url without padding:
/// `{"v":1,"n":name,"m":dripper,"d":dose dg,"w":water g,"t":°C,"e":finish s,
/// "p":[[at s, to g, kind?, note?], …]}`. Plain pours leave the kind out.
/// Early payloads had `"r":ratio×10` instead of the water; they still open.
abstract final class RecipeCodec {
  static const version = 1;

  /// Finds a payload in a link (`dialin://r/…`, `…/#/r/…`, `…/r/…`) inside
  /// any text, or takes the text as the bare payload.
  static final _inLink = RegExp('(?:^|[/#])r/([A-Za-z0-9_-]{8,})');
  static final _bare = RegExp(r'^[A-Za-z0-9_-]{8,}$');

  static String encode(FilterRecipe r) {
    final json = <String, Object?>{
      'v': version,
      if (r.name.isNotEmpty) 'n': r.name,
      'm': r.dripper.name,
      'd': r.doseDg,
      'w': r.waterG,
      't': r.tempC,
      'e': r.finishSeconds,
      'p': [
        for (final p in r.pours)
          [
            p.atSeconds,
            p.toGrams,
            if (p.kind != PourKind.pour || p.note != null) p.kind.name,
            if (p.note != null) p.note,
          ],
      ],
    };
    return base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  }

  /// The recipe in [payload]; `null` when it isn't one.
  static FilterRecipe? decode(String payload) {
    try {
      final bytes = base64Url.decode(base64Url.normalize(payload.trim()));
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, Object?>) return null;
      final v = json['v'];
      if (v is! int || v > version) return null;
      final pours = <Pour>[];
      for (final p in json['p']! as List<Object?>) {
        final list = p! as List<Object?>;
        final kind = list.length > 2 ? list[2]! as String : null;
        pours.add(
          Pour(
            atSeconds: list[0]! as int,
            toGrams: list[1]! as int,
            kind: kind == null ? PourKind.pour : PourKind.values.byName(kind),
            note: list.length > 3 ? list[3] as String? : null,
          ),
        );
      }
      final dripper = json['m'] as String?;
      final dose = json['d']! as int;
      final water =
          json['w'] as int? ?? (dose * (json['r']! as int) / 100).round();
      return FilterRecipe(
        name: (json['n'] as String?) ?? '',
        dripper: Dripper.values.firstWhere(
          (d) => d.name == dripper,
          orElse: () => Dripper.other,
        ),
        doseDg: dose,
        waterG: water,
        tempC: json['t']! as int,
        finishSeconds: json['e'] as int?,
        pours: pours,
      );
    } on Object {
      return null;
    }
  }

  /// The payload in a shared link or message, or [text] itself if it is a
  /// bare payload; `null` when there is none.
  static String? payloadIn(String text) {
    final trimmed = text.trim();
    final link = _inLink.firstMatch(trimmed);
    if (link != null) return link.group(1);
    return _bare.hasMatch(trimmed) ? trimmed : null;
  }

  /// The recipe in a shared link, message or bare payload.
  static FilterRecipe? parse(String text) {
    final payload = payloadIn(text);
    return payload == null ? null : decode(payload);
  }

  /// A link to [recipe] under [base], e.g. `dialin://r/` or
  /// `https://example.com/#/r/`.
  static String link(FilterRecipe recipe, String base) =>
      '$base${encode(recipe)}';
}
