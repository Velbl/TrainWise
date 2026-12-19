import 'package:flutter/material.dart';

/// One line that shrinks when it doesn't fit, e.g. with a large system text
/// size. For short labels in a fixed space, where breaking or cutting a word
/// would be worse.
class FitText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Alignment alignment;
  const FitText(
    this.text, {
    super.key,
    this.style,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, maxLines: 1, style: style),
  );
}
