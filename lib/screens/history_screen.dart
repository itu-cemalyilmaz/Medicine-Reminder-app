import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';

import '../services/db.dart';


class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Map<String, int>? _stats;
  List<Map<String, Object?>> _logs = const [];
  List<_DailyAdherencePoint> _adherenceSeries = const [];
  int _currentStreak = 0;
  int _bestStreak = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final database = AppDatabase();
    final stats = await database.statsLast7Days();
    final db = await database.db;
    final now = DateTime.now();
    final since = now.subtract(const Duration(days: 14));
    final rows = await db.rawQuery(
      '''
      SELECT l.*, m.name, m.dose
      FROM intake_log l
      JOIN medicine m ON m.id = l.medicine_id
      WHERE l.scheduled_at >= ?
      ORDER BY l.scheduled_at DESC
      ''',
      [since.toIso8601String()],
    );
    final series = _buildDailySeries(rows, now);
    final streaks = _calculateStreaks(rows);
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _logs = rows;
      _adherenceSeries = series;
      _currentStreak = streaks.current;
      _bestStreak = streaks.best;
      _loading = false;
    });
  }

  static List<_DailyAdherencePoint> _buildDailySeries(
    List<Map<String, Object?>> rows,
    DateTime now,
  ) {
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    final points = <DateTime, _DailyAdherencePoint>{};
    for (var i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      points[day] = _DailyAdherencePoint(day: day);
    }
    for (final row in rows) {
      final scheduled = DateTime.parse(row['scheduled_at'] as String);
      final key = DateTime(scheduled.year, scheduled.month, scheduled.day);
      final bucket = points[key];
      if (bucket == null) continue;
      bucket.total++;
      if ((row['status'] as String) == 'taken') {
        bucket.completed++;
      }
    }
    return points.values.toList();
  }



  static _StreakStats _calculateStreaks(List<Map<String, Object?>> rows) {
    var current = 0;
    var best = 0;
    for (final row in rows) {
      final status = row['status'] as String;
      if (status == 'taken') {
        current++;
        best = math.max(best, current);
      } else {
        current = 0;
      }
    }
    return _StreakStats(current: current, best: best);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final stats = _stats;
    if (_loading && stats == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final theme = Theme.of(context);
    final taken = stats?['taken'] ?? 0;
    final missed = stats?['missed'] ?? 0;
    final snoozed = stats?['snoozed'] ?? 0;
    final rawTotal = taken + missed + snoozed;
    final adherence = rawTotal == 0 ? 0.0 : taken / rawTotal;
    final snoozedRate = rawTotal == 0 ? 0.0 : snoozed / rawTotal;

    return Scaffold(
      appBar: AppBar(title: Text(loc.historyTitle)),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _OverviewCard(
                    adherence: adherence,
                    taken: taken,
                    missed: missed,
                    snoozed: snoozed,
                    currentStreak: _currentStreak,
                    longestStreak: _bestStreak,
                    loc: loc,
                  ),
                  const SizedBox(height: 16),
                  _buildKpis(
                    theme,
                    loc,
                    adherence,
                    snoozedRate,
                    rawTotal,
                    taken,
                  ),
                  const SizedBox(height: 16),
                  _buildTrendSection(theme, loc),
                  const SizedBox(height: 16),
                  _buildTimelineSection(theme, loc),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpis(
    ThemeData theme,
    AppLocalizations loc,
    double adherence,
    double snoozedRate,
    int total,
    int taken,
  ) {
    final effective = adherence * (1 - snoozedRate);
    final pending = math.max(total - taken, 0);
    final adherenceTrend = adherence >= 0.85
        ? loc.historyKpiAdherenceTrendSteady
        : loc.historyKpiAdherenceTrendImprove;
    final streakTrend = _bestStreak == 0
        ? loc.historyKpiStreakStart
        : loc.historyKpiStreakBest(_bestStreak);
    final onTimeTrend = pending == 0
        ? loc.historyKpiOnTimeUpToDate
        : loc.historyKpiOnTimePending(pending);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _KpiCard(
          icon: Icons.bolt,
          label: loc.historyKpiAdherenceLabel,
          value: '${(adherence * 100).toStringAsFixed(0)}%',
          trend: adherenceTrend,
          accent: theme.colorScheme.primary,
        ),
        _KpiCard(
          icon: Icons.local_fire_department,
          label: loc.historyKpiStreakLabel,
          value: '${_currentStreak}x',
          trend: streakTrend,
          accent: theme.colorScheme.tertiary,
        ),
        _KpiCard(
          icon: Icons.punch_clock,
          label: loc.historyKpiOnTimeLabel,
          value: '${(effective * 100).toStringAsFixed(0)}%',
          trend: onTimeTrend,
          accent: theme.colorScheme.secondary,
        ),
      ],
    );
  }

  Widget _buildTrendSection(ThemeData theme, AppLocalizations loc) {
    final points = _adherenceSeries;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: loc.historyTrendTitle,
            icon: Icons.show_chart,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          if (points.isEmpty)
            Text(
              loc.historyTrendEmpty,
              style:
                  theme.textTheme.bodyMedium!.copyWith(color: theme.hintColor),
            )
          else
            _MiniBarChart(points: points, localeName: loc.localeName),
        ],
      ),
    );
  }



  Widget _buildTimelineSection(ThemeData theme, AppLocalizations loc) {
    final formatter = DateFormat('dd.MM HH:mm', loc.localeName);
    final rows = _logs.take(12).toList();
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: loc.historyTimelineTitle,
            icon: Icons.timeline,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Text(
              loc.noLogs,
              style:
                  theme.textTheme.bodyMedium!.copyWith(color: theme.hintColor),
            )
          else
            Column(
              children: [
                for (final row in rows)
                  _TimelineTile(
                    title: row['name'] as String,
                    subtitle: _formatSubtitle(row, formatter, loc),
                    status: row['status'] as String,
                    loc: loc,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  String _formatSubtitle(
    Map<String, Object?> row,
    DateFormat formatter,
    AppLocalizations loc,
  ) {
    final scheduled = DateTime.parse(row['scheduled_at'] as String);
    final takenAtRaw = row['taken_at'] as String?;
    final takenAt = takenAtRaw != null ? DateTime.parse(takenAtRaw) : null;
    final subtitle = [
      loc.plannedAt(formatter.format(scheduled)),
      if (takenAt != null) loc.takenAt(formatter.format(takenAt)),
    ].join(' \u2022 ');
    return subtitle;
  }


}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.adherence,
    required this.taken,
    required this.missed,
    required this.snoozed,
    required this.currentStreak,
    required this.longestStreak,
    required this.loc,
  });
  final double adherence;
  final int taken;
  final int missed;
  final int snoozed;
  final int currentStreak;
  final int longestStreak;
  final AppLocalizations loc;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 420;
          final gauge = SizedBox(
            width: 140,
            height: 140,
            child: CustomPaint(
              painter: _GaugePainter(
                adherence: adherence,
                backgroundColor: _opacity(Colors.white, .2),
                fillColor: Colors.white,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(adherence * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.displaySmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc.overviewAdherenceLabel,
                      style: theme.textTheme.labelMedium!
                          .copyWith(color: Colors.white70),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ),
          );
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.overviewTherapySnapshot,
                style: theme.textTheme.titleLarge!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                loc.overviewMomentumMessage(currentStreak, longestStreak),
                style:
                    theme.textTheme.bodyMedium!.copyWith(color: Colors.white70),
                softWrap: true,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _OverviewChip(
                    label: loc.statsTaken,
                    value: '$taken',
                    icon: Icons.check_circle,
                  ),
                  _OverviewChip(
                    label: loc.statsMissed,
                    value: '$missed',
                    icon: Icons.cancel,
                  ),
                  _OverviewChip(
                    label: loc.statsSnoozed,
                    value: '$snoozed',
                    icon: Icons.snooze,
                  ),
                ],
              ),
            ],
          );
          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: gauge),
                const SizedBox(height: 20),
                details,
              ],
            );
          }
          return Row(
            children: [
              Flexible(
                flex: 0,
                fit: FlexFit.loose,
                child: gauge,
              ),
              const SizedBox(width: 20),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

class _OverviewChip extends StatelessWidget {
  const _OverviewChip({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.white70),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });
  final String title;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium!
              .copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.trend,
    required this.accent,
  });
  final IconData icon;
  final String label;
  final String value;
  final String trend;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: _opacity(accent, .15),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(height: 12),
              Text(label, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(
                value,
                style: theme.textTheme.headlineSmall!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(trend, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyAdherencePoint {
  _DailyAdherencePoint({required this.day});
  final DateTime day;
  int completed = 0;
  int total = 0;
  double get adherence => total == 0 ? 0 : completed / total;

  String label(String localeName) => DateFormat.E(localeName).format(day);
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart({required this.points, required this.localeName});
  final List<_DailyAdherencePoint> points;
  final String localeName;
  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxValue = points.fold<double>(
      0,
      (value, e) => math.max(value, e.adherence),
    );
    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((point) {
          const baseline = 12.0;
          final barHeight = maxValue == 0
              ? baseline
              : (point.adherence / maxValue) * 110 + baseline;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${(point.adherence * 100).round()}%'),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: barHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        _opacity(Theme.of(context).colorScheme.primary, .7),
                        Theme.of(context).colorScheme.primary,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  point.label(localeName),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}



Color _opacity(Color color, double opacity) {
  final clamped = opacity.clamp(0.0, 1.0);
  return color.withAlpha((clamped * 255).round());
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.loc,
  });
  final String title;
  final String subtitle;
  final String status;
  final AppLocalizations loc;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _statusColor(status, theme);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: _opacity(color, .15),
        child: Icon(_statusIcon(status), color: color),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(
        _statusLabel(status),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'taken':
        return loc.statusTaken;
      case 'snoozed':
        return loc.statusSnoozed;
      case 'missed':
        return loc.statusMissed;
      default:
        return status;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'taken':
        return Icons.check;
      case 'snoozed':
        return Icons.snooze;
      case 'missed':
        return Icons.close;
      default:
        return Icons.circle;
    }
  }

  Color _statusColor(String status, ThemeData theme) {
    switch (status) {
      case 'taken':
        return Colors.green;
      case 'snoozed':
        return theme.colorScheme.secondary;
      case 'missed':
        return Colors.redAccent;
      default:
        return theme.colorScheme.primary;
    }
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.adherence,
    required this.backgroundColor,
    required this.fillColor,
  });
  final double adherence;
  final Color backgroundColor;
  final Color fillColor;
  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 12.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    final startAngle = -math.pi * 3 / 4;
    final sweepAngle = math.pi * 3 / 2;
    final paintBackground = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final paintForeground = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, paintBackground);
    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle * adherence.clamp(0, 1),
      false,
      paintForeground,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.adherence != adherence;
  }
}

class _StreakStats {
  const _StreakStats({required this.current, required this.best});
  final int current;
  final int best;
}
