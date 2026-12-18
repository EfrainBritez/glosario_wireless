import 'package:flutter/material.dart';

/// Texto que reduce su tamaño hasta caber en [maxLines] líneas.
/// Sirve para siglas largas como "CRC-12, CRC-16, CRC-CCITT, CRC-32".
class AutoFitText extends StatelessWidget {
  const AutoFitText(
    this.text, {
    super.key,
    required this.style,
    required this.maxFont,
    required this.minFont,
    this.maxLines = 3,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final double maxFont;
  final double minFont;
  final int maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = maxFont;
        while (size > minFont) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style.copyWith(fontSize: size)),
            textDirection: TextDirection.ltr,
            maxLines: maxLines,
          )..layout(maxWidth: constraints.maxWidth);
          final fits = !painter.didExceedMaxLines &&
              painter.width <= constraints.maxWidth + 0.5;
          painter.dispose();
          if (fits) break;
          size -= 2;
        }
        return Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }
}
