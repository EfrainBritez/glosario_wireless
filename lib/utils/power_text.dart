import 'package:flutter/widgets.dart';

/// Detecta potencias escritas como 2^56, X^16, 2^(n−k), m^e...
final RegExp _power = RegExp(r'\^(\([^)]*\)|[0-9]+|[A-Za-z])');

/// Convierte el texto en spans, dibujando las potencias como superíndices
/// reales (sin depender de caracteres Unicode que algunas fuentes no tienen).
List<InlineSpan> powerSpans(String text, TextStyle style) {
  final fontSize = style.fontSize ?? 14;
  final spans = <InlineSpan>[];
  var last = 0;

  for (final match in _power.allMatches(text)) {
    if (match.start > last) {
      spans.add(TextSpan(text: text.substring(last, match.start), style: style));
    }
    var exponent = match.group(1)!;
    if (exponent.startsWith('(') && exponent.endsWith(')')) {
      exponent = exponent.substring(1, exponent.length - 1);
    }
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Transform.translate(
          offset: Offset(0, -fontSize * 0.42),
          child: Text(
            exponent,
            style: style.copyWith(fontSize: fontSize * 0.68),
          ),
        ),
      ),
    );
    last = match.end;
  }

  if (last < text.length) {
    spans.add(TextSpan(text: text.substring(last), style: style));
  }
  return spans;
}
