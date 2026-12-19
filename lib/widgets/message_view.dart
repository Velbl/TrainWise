import 'package:flutter/material.dart';

import '../theme/tw_theme.dart';

/// A centered icon, title and text: empty states and blocking problems.
class MessageView extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  const MessageView({
    super.key,
    required this.icon,
    this.iconColor = TwColors.textDisabled,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(TwSpace.xl),
        child: Column(
          children: [
            Icon(icon, size: 48, color: iconColor),
            const SizedBox(height: TwSpace.m),
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: TwSpace.s),
            Text(
              body,
              style: text.bodyMedium?.copyWith(color: TwColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
