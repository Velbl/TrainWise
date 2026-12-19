import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../theme/tw_theme.dart';
import '../utils/progress.dart';
import 'fit_text.dart';

/// How far back a chart looks.
enum ChartRange {
  month(1),
  quarter(3),
  half(6),
  year(12),
  all(null);

  final int? months;
  const ChartRange(this.months);

  DateTime? start(DateTime today) => months == null
      ? null
      : DateTime(today.year, today.month - months!, today.day);
}

class RangePicker extends StatelessWidget {
  final ChartRange value;
  final ValueChanged<ChartRange> onChanged;
  const RangePicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ChartRange>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 44),
        ),
        segments: [
          for (final r in ChartRange.values)
            ButtonSegment(
              value: r,
              label: Text(switch (r) {
                ChartRange.year => t.rangeYear,
                ChartRange.all => t.rangeAll,
                _ => t.rangeMonths(r.months!),
              }, maxLines: 1),
            ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

/// "19 Dec", with the year when it isn't this one.
String shortDate(BuildContext context, DateTime day) {
  final locale = Localizations.localeOf(context).toString();
  return (day.year == DateTime.now().year
          ? DateFormat.MMMd(locale)
          : DateFormat.yMMMd(locale))
      .format(day);
}

/// One line over time. Touching it shows the date and the value.
class TrendChart extends StatelessWidget {
  /// In order of date, not empty.
  final List<Point> points;
  final Color color;
  final String Function(double) format;

  /// Measured values shown as dots behind the line, e.g. daily weights.
  final List<Point> raw;

  /// Dashed straight line.
  final ({double start, double perDay})? trend;

  /// Dashed horizontal line.
  final double? goal;
  final bool fromZero;

  /// Color and extra tooltip text for each point.
  final (Color, String) Function(int index)? mark;

  const TrendChart({
    super.key,
    required this.points,
    required this.color,
    required this.format,
    this.raw = const [],
    this.trend,
    this.goal,
    this.fromZero = false,
    this.mark,
  });

  static const _axisWidth = 44.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = text.labelSmall?.copyWith(color: TwColors.textMuted);
    final first = points.first.day;
    double x(DateTime d) => daysBetween(first, d).toDouble();
    final last = x(points.last.day);
    final scale = axisScale([
      for (final p in points) p.value,
      for (final p in raw) p.value,
      ?goal,
    ], fromZero: fromZero);
    double inside(double v) => v.clamp(scale.min, scale.max);
    final dense = points.length > 40;
    FlDotCirclePainter dot(Color c, double radius) => FlDotCirclePainter(
      radius: radius,
      color: c,
      strokeWidth: 2,
      strokeColor: TwColors.surface,
    );
    return Semantics(
      label: t.chartSummary(
        '${shortDate(context, first)} ${format(points.first.value)}',
        '${shortDate(context, points.last.day)} ${format(points.last.value)}',
      ),
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: LineChart(
              duration: Duration.zero,
              LineChartData(
                minX: last == 0 ? -1 : 0,
                maxX: last == 0 ? 1 : last,
                minY: scale.min,
                maxY: scale.max,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: scale.step,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: TwColors.surfaceHigh, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _axisWidth,
                      interval: scale.step,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: SizedBox(
                          width: _axisWidth - TwSpace.s,
                          child: FitText(
                            alignment: Alignment.centerRight,
                            format(value),
                            style: text.labelSmall?.copyWith(
                              color: TwColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (goal case final y?)
                      HorizontalLine(
                        y: y,
                        color: TwColors.textMuted,
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: text.labelSmall?.copyWith(
                            color: TwColors.textMuted,
                          ),
                          labelResolver: (_) => format(y),
                        ),
                      ),
                  ],
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [for (final p in points) FlSpot(x(p.day), p.value)],
                    color: color,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      checkToShowDot: (spot, _) =>
                          mark != null ||
                          (!dense && raw.isEmpty) ||
                          spot.x == last,
                      getDotPainter: (_, _, _, i) =>
                          dot(mark?.call(i).$1 ?? color, 4.5),
                    ),
                  ),
                  if (raw.isNotEmpty)
                    LineChartBarData(
                      spots: [for (final p in raw) FlSpot(x(p.day), p.value)],
                      color: color.withValues(alpha: 0.5),
                      barWidth: 0,
                      dotData: FlDotData(
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: dense ? 1.5 : 2.5,
                          color: color.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  if (trend case final line? when last > 0)
                    LineChartBarData(
                      spots: [
                        FlSpot(0, inside(line.start)),
                        FlSpot(last, inside(line.start + line.perDay * last)),
                      ],
                      color: TwColors.textMuted,
                      barWidth: 1.5,
                      dashArray: const [4, 4],
                      dotData: const FlDotData(show: false),
                    ),
                ],
                lineTouchData: LineTouchData(
                  touchSpotThreshold: 32,
                  getTouchedSpotIndicator: (bar, indexes) => [
                    for (final _ in indexes)
                      bar.dashArray != null || bar.barWidth == 0
                          ? null
                          : TouchedSpotIndicatorData(
                              const FlLine(
                                color: TwColors.textMuted,
                                strokeWidth: 1,
                              ),
                              FlDotData(
                                getDotPainter: (_, _, _, i) =>
                                    dot(mark?.call(i).$1 ?? color, 6),
                              ),
                            ),
                  ],
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: 200,
                    getTooltipColor: (_) => TwColors.surfaceHigh,
                    getTooltipItems: (spots) => [
                      for (final s in spots)
                        if (s.barIndex != 0)
                          null
                        else
                          LineTooltipItem(
                            '${shortDate(context, points[s.spotIndex].day)}\n',
                            text.labelSmall!.copyWith(
                              color: TwColors.textMuted,
                            ),
                            children: [
                              TextSpan(
                                text: format(s.y),
                                style: text.labelLarge?.copyWith(
                                  color: TwColors.text,
                                ),
                              ),
                              if (raw.isNotEmpty)
                                TextSpan(
                                  text:
                                      ' ${t.average}\n'
                                      '${format(raw[s.spotIndex].value)}',
                                ),
                              if (mark case final mark?)
                                TextSpan(text: '\n${mark(s.spotIndex).$2}'),
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: TwSpace.xs),
          Padding(
            padding: const EdgeInsets.only(left: _axisWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(shortDate(context, first), style: dates),
                if (last > 0)
                  Text(shortDate(context, points.last.day), style: dates),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small line without axes, next to a number that says the same.
class Sparkline extends StatelessWidget {
  final List<Point> points;
  final Color color;
  const Sparkline({super.key, required this.points, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 44,
      width: double.infinity,
      child: points.length < 2
          ? null
          : CustomPaint(painter: _SparkPainter(points, color)),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  final List<Point> points;
  final Color color;
  _SparkPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 4.0;
    final values = points.map((p) => p.value);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final days = daysBetween(points.first.day, points.last.day);
    final area = Size(size.width - 2 * edge, size.height - 2 * edge);
    Offset at(Point p) => Offset(
      edge + area.width * daysBetween(points.first.day, p.day) / days,
      high == low
          ? size.height / 2
          : edge + area.height * (high - p.value) / (high - low),
    );
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(at(points.last), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.points != points || old.color != color;
}

/// A thin horizontal bar, [fraction] 0-1.
class ValueBar extends StatelessWidget {
  final double fraction;
  final Color color;
  const ValueBar({super.key, required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(TwSpace.xs),
      child: LinearProgressIndicator(
        value: fraction,
        minHeight: 6,
        color: color,
        backgroundColor: TwColors.surfaceHigh,
      ),
    ),
  );
}

/// A card with a title, used by Home, Body and Progress.
class SectionCard extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  final List<Widget> children;
  const SectionCard({
    super.key,
    required this.title,
    this.trailing,
    this.onTap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (trailing == null)
                    Expanded(child: Text(title, style: text.labelLarge))
                  else
                    Text(title, style: text.labelLarge),
                  const SizedBox(width: TwSpace.s),
                  if (trailing case final value?)
                    Expanded(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: text.bodySmall,
                      ),
                    ),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
