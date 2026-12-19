# Design system

TrainWise shares FinWise's look. `lib/theme/tw_theme.dart` is the source of
truth; a test fails when a page or widget uses a literal color, font size or
radius.

| Token | Hex | Meaning |
|---|---|---|
| bg / surface / surfaceHigh / outline | `#14161F` / `#1E2432` / `#2A3142` / `#3A3F50` | surfaces |
| accent (mint) | `#4ECDC4` | actions, selected, done |
| positive | `#2ECC71` | personal record, goal reached |
| negative | `#FF6B6B` | errors, delete |
| warning | `#FFB84D` | warnings, sync pending too long |
| body (blue) | `#4A9FFF` | body |
| strength (purple) | `#B084CC` | strength, training types (three shades, always with a label) |
| food (orange) | `#FF8C42` | food |
| textMuted / textDisabled | `#9CA3AF` / `#6B7280` | secondary text |

- Radii 8 (chips, inputs), 12 (buttons, cards), 20 (sheets, dialogs).
- Spacing 4 / 8 / 16 / 24 / 32. Text sizes 12 / 13 / 15 / 18 / 24 / 32, Roboto.
- One primary button per screen: `FilledButton`, mint, 48 px high.
- SnackBars only for errors and undo. Success is shown in place.
- Home tiles switch tabs with `AppNav.goTo`; push a page only for details.
- Charts (`lib/widgets/trend_chart.dart`): one line, one axis, 2 px, blue for
  body, purple for strength and orange for food. Touching shows date and value. Dashed lines are
  trends and goals. A chart never has two y-axes.
- Rings (`TargetRing`) show today against a daily target. Under or over is
  neutral; a check mark means on target (kcal: within 10%).
- Training types use `TwColors.typeShades`, always with the name beside them.
- Roboto is the only bundled font: symbols it lacks (such as arrows) show as
  boxes offline. Use an icon instead.
- Touch targets are at least 48 x 48. Secondary text is `textMuted`;
  `textDisabled` is too dark to read and only for decoration.
- Logo: `images/logo.svg`, the same gradient tile as FinWise with a "T".
