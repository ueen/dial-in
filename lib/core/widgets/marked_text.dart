import 'package:flutter/widgets.dart';

/// Spans for a translated string in which `**words**` are bold, so a
/// sentence can stress a word in every language without splitting it into
/// separate strings.
List<InlineSpan> markedSpans(String text, {TextStyle? bold}) {
  final strong = bold ?? const TextStyle(fontWeight: FontWeight.w800);
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        TextSpan(text: parts[i], style: i.isOdd ? strong : null),
  ];
}

/// A [Text] whose `**words**` are bold (see [markedSpans]).
class MarkedText extends StatelessWidget {
  const MarkedText(this.text, {this.style, this.bold, super.key});

  final String text;
  final TextStyle? style;
  final TextStyle? bold;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(children: markedSpans(text, bold: bold)),
    style: style,
  );
}
