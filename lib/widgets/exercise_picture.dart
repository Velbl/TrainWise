import 'package:flutter/material.dart';

import '../data/exercise_pictures.dart';
import '../theme/tw_theme.dart';

/// The built-in picture of an exercise, or a plain icon without one.
///
/// Read from the app's own files: it works offline and never waits. Decoded
/// at the size shown, so a long list stays light.
class ExercisePictureView extends StatelessWidget {
  final String? catalogId;
  final double size;

  /// Read out by screen readers. Null skips the picture: in lists the
  /// name is already next to it.
  final String? description;

  const ExercisePictureView({
    super.key,
    required this.catalogId,
    this.size = 48,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final picture = ExercisePicture.of(catalogId);
    final radius = BorderRadius.circular(TwRadius.small);
    final Widget child = picture == null
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: TwColors.surfaceHigh,
              borderRadius: radius,
            ),
            child: const Icon(Icons.fitness_center, color: TwColors.textMuted),
          )
        : DecoratedBox(
            // The drawings are black on white.
            decoration: BoxDecoration(
              color: TwColors.text,
              borderRadius: radius,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Image.asset(
                picture.asset,
                fit: BoxFit.contain,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.fitness_center,
                  color: TwColors.textMuted,
                ),
              ),
            ),
          );
    final box = SizedBox(width: size, height: size, child: child);
    return description == null
        ? ExcludeSemantics(child: box)
        : Semantics(image: true, label: description, child: box);
  }
}
