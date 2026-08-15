import 'package:flutter/material.dart';
import 'settings_screen.dart';
import 'plan_summary_screen.dart';
import '../../domain/workout_history.dart';
import '../../domain/workout_plan.dart';

enum _ChartPeriod { day, week, month }

class _ChartPoint {
  final int slot;
  final int count;
  _ChartPoint(this.slot, this.count);
}

class _ChartResult {
  final List<_ChartPoint> points;
  final List<String> allLabels;
  _ChartResult(this.points, this.allLabels);
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<WorkoutHistoryEntry> _allHistory = [];
  List<WorkoutHistoryEntry> _planHistory = [];
  Map<String, String> _planNames = {};
  bool _loaded = false;
  bool _expanded = false;
  _ChartPeriod _period = _ChartPeriod.week;

  // NEU: Chart-Auswahl lebt jetzt hier, damit sie von überall auf der Seite geschlossen werden kann
  int? _selectedChartIndex;
  bool _suppressNextClear = false;

  @override
  void initState() {
    super.initState();
    _load();
    WorkoutHistoryService.version.addListener(_load);
  }

  @override
  void dispose() {
    WorkoutHistoryService.version.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final history = await WorkoutHistoryService.getAll();
    final plans = await WorkoutPlanService.getAll();
    if (mounted) {
      setState(() {
        _allHistory = history;
        _planHistory = history.where((e) => e.planId != null).toList();
        _planNames = {for (final p in plans) p.id: p.name};
        _loaded = true;
      });
    }
  }

  String _displayName(WorkoutHistoryEntry entry) =>
      _planNames[entry.planId] ?? entry.planName ?? 'Trainingsplan';

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  DateTime _mondayOf(DateTime d) =>
      DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

  _ChartResult _chartData() {
    final now = DateTime.now();
    const weekdayNames = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    const monthNames = [
      'Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun',
      'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'
    ];

    switch (_period) {
      case _ChartPeriod.day:
        final monday = _mondayOf(now);
        final todayIndex = now.weekday - 1;
        final points = <_ChartPoint>[];
        for (var i = 0; i <= todayIndex; i++) {
          final day = monday.add(Duration(days: i));
          final count = _planHistory
              .where((e) =>
                  e.date.year == day.year &&
                  e.date.month == day.month &&
                  e.date.day == day.day)
              .length;
          points.add(_ChartPoint(i, count));
        }
        return _ChartResult(points, weekdayNames);

      case _ChartPeriod.week:
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
        final ranges = [
          [1, 7],
          [8, 14],
          [15, 21],
          [22, daysInMonth],
        ];
        final currentWeekIndex =
            ranges.indexWhere((r) => now.day >= r[0] && now.day <= r[1]);
        final points = <_ChartPoint>[];
        for (var i = 0; i <= currentWeekIndex; i++) {
          final start = DateTime(now.year, now.month, ranges[i][0]);
          final end = DateTime(now.year, now.month, ranges[i][1])
              .add(const Duration(days: 1));
          final count = _planHistory
              .where((e) => !e.date.isBefore(start) && e.date.isBefore(end))
              .length;
          points.add(_ChartPoint(i, count));
        }
        return _ChartResult(
            points, ['1. Woche', '2. Woche', '3. Woche', '4. Woche']);

      case _ChartPeriod.month:
        final currentMonthIndex = now.month - 1;
        final points = <_ChartPoint>[];
        for (var i = 0; i <= currentMonthIndex; i++) {
          final count = _planHistory
              .where((e) => e.date.year == now.year && e.date.month == i + 1)
              .length;
          points.add(_ChartPoint(i, count));
        }
        return _ChartResult(points, monthNames);
    }
  }

  int _weekStreak() {
    final currentWeekStart = _mondayOf(DateTime.now());
    final currentWeekEnd = currentWeekStart.add(const Duration(days: 7));
    final currentWeekHasWorkout = _planHistory.any(
        (e) => !e.date.isBefore(currentWeekStart) && e.date.isBefore(currentWeekEnd));

    var week = currentWeekHasWorkout
        ? currentWeekStart
        : currentWeekStart.subtract(const Duration(days: 7));
    var streak = 0;
    while (true) {
      final weekEnd = week.add(const Duration(days: 7));
      final hasWorkout = _planHistory
          .any((e) => !e.date.isBefore(week) && e.date.isBefore(weekEnd));
      if (!hasWorkout) break;
      streak++;
      week = week.subtract(const Duration(days: 7));
      if (streak > 104) break;
    }
    return streak;
  }

  // NEU: von überall auf der Seite aufrufbar
  void _clearChartSelection() {
    if (_suppressNextClear) {
      _suppressNextClear = false;
      return;
    }
    if (_selectedChartIndex != null) {
      setState(() => _selectedChartIndex = null);
    }
  }

  void _selectChartIndex(int index) {
    setState(() {
      _selectedChartIndex = index;
      _suppressNextClear = true; // verhindert, dass der gleiche Tap es sofort wieder schließt
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalWorkouts = _planHistory.length;
    final totalReps = _planHistory.fold<int>(0, (sum, e) => sum + e.totalReps);
    final streak = _weekStreak();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        // NEU: Tap irgendwo auf der Seite schließt den Chart-Tooltip
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _clearChartSelection,
          child: !_loaded
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Colors.cyanAccent, Color(0xFF8E2DE2)],
                          ),
                        ),
                        child: const Icon(Icons.person,
                            color: Colors.white, size: 44),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text('Level 1',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                            child: _StatPlaceholder(
                                label: 'TRAININGS', value: '$totalWorkouts')),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _StatPlaceholder(
                                label: 'REPS GESAMT', value: '$totalReps')),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF17171F),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.local_fire_department,
                                        color: Colors.orange, size: 20),
                                    Text(' $streak',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text('WOCHEN-STREAK',
                                    style: TextStyle(
                                        color: Colors.white38,
                                        fontSize: 9,
                                        letterSpacing: 1)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text('AKTIVITÄT',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _ActivityChart(
                      data: _chartData(),
                      period: _period,
                      selectedIndex: _selectedChartIndex,
                      onSelect: _selectChartIndex,
                      onPeriodChanged: (p) => setState(() {
                        _period = p;
                        _selectedChartIndex = null;
                      }),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Text('LETZTE WORKOUTS',
                            style: TextStyle(
                                color: Colors.white38,
                                fontSize: 11,
                                letterSpacing: 1,
                                fontWeight: FontWeight.bold)),
                        const Spacer(),
                        if (_planHistory.length > 1)
                          IconButton(
                            icon: AnimatedRotation(
                              turns: _expanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: const Icon(Icons.keyboard_arrow_down,
                                  color: Colors.white54),
                            ),
                            onPressed: () =>
                                setState(() => _expanded = !_expanded),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (_planHistory.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('Noch keine Trainingspläne absolviert.',
                            style: TextStyle(color: Colors.white38, fontSize: 13)),
                      )
                    else if (!_expanded)
                      _HistoryCard(
                        entry: _planHistory.first,
                        title: _displayName(_planHistory.first),
                        dateLabel: _formatDate(_planHistory.first.date),
                        durationLabel:
                            _formatDuration(_planHistory.first.totalDuration),
                        onTap: () => _openEntry(_planHistory.first),
                      )
                    else
                      Container(
                        height: 4 * 76,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF17171F), // NEU: gleiche Farbe wie Aktivität-Box
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12), // NEU: gleicher Rahmen wie Aktivität-Box
                        ),
                        child: ListView.separated(
                          itemCount: _planHistory.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final entry = _planHistory[i];
                            return _HistoryCard(
                              entry: entry,
                              title: _displayName(entry),
                              dateLabel: _formatDate(entry.date),
                              durationLabel:
                                  _formatDuration(entry.totalDuration),
                              onTap: () => _openEntry(entry),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 28),
                    const Text('BADGES',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17171F),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Text(
                        'Bald verfügbar.',
                        style: TextStyle(color: Colors.white38, fontSize: 13),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  void _openEntry(WorkoutHistoryEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlanSummaryScreen.history(
          entry: entry,
          displayName: _displayName(entry),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final WorkoutHistoryEntry entry;
  final String title;
  final String dateLabel;
  final String durationLabel;
  final VoidCallback onTap;

  const _HistoryCard({
    required this.entry,
    required this.title,
    required this.dateLabel,
    required this.durationLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF17171F),
      elevation: 0,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(dateLabel,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
              Text('${entry.totalReps} Reps',
                  style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
              const SizedBox(width: 10),
              Text(durationLabel,
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPlaceholder extends StatelessWidget {
  final String label;
  final String value;

  const _StatPlaceholder({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 10, letterSpacing: 1)),
        ],
      ),
    );
  }
}

// NEU: keine eigene interne Auswahl mehr, wird komplett vom Profil gesteuert
class _ActivityChart extends StatelessWidget {
  final _ChartResult data;
  final _ChartPeriod period;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<_ChartPeriod> onPeriodChanged;

  const _ActivityChart({
    required this.data,
    required this.period,
    required this.selectedIndex,
    required this.onSelect,
    required this.onPeriodChanged,
  });

  String _labelFor(_ChartPeriod p) => switch (p) {
        _ChartPeriod.day => 'Tag',
        _ChartPeriod.week => 'Woche',
        _ChartPeriod.month => 'Monat',
      };

  @override
  Widget build(BuildContext context) {
    final points = data.points;
    final totalSlots = data.allLabels.length;
    final counts = points.map((p) => p.count).toList();
    final rawMax =
        (counts.isEmpty ? 0 : counts.reduce((a, b) => a > b ? a : b));
    final displayMax = rawMax.isOdd ? rawMax + 1 : (rawMax == 0 ? 2 : rawMax);
    final midVal = displayMax ~/ 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17171F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: _ChartPeriod.values.map((p) {
              final active = p == period;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onPeriodChanged(p),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF8E2DE2) : Colors.white10,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _labelFor(p),
                      style: TextStyle(
                        color: active ? Colors.white : Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 22,
                height: 120,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$displayMax',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 10)),
                    Text('$midVal',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 10)),
                    const Text('0',
                        style: TextStyle(color: Colors.white38, fontSize: 10)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    const h = 120.0;
                    final stepX = totalSlots > 1 ? w / (totalSlots - 1) : w;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final index = (details.localPosition.dx / stepX)
                            .round()
                            .clamp(0, totalSlots - 1);
                        if (index < points.length) {
                          onSelect(index); // fires before parent's onTap (down vs up)
                        }
                      },
                      child: SizedBox(
                        width: w,
                        height: h,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CustomPaint(
                              size: Size(w, h),
                              painter: _LineChartPainter(
                                points: points,
                                totalSlots: totalSlots,
                                maxVal: displayMax,
                                selected: selectedIndex,
                              ),
                            ),
                            if (selectedIndex != null &&
                                selectedIndex! < points.length)
                              _buildTooltip(w, h, stepX, displayMax),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 14,
            child: Padding(
              padding: const EdgeInsets.only(left: 30),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final stepX = totalSlots > 1 ? w / (totalSlots - 1) : w;
                  return Stack(
                    children: List.generate(totalSlots, (i) {
                      final x = stepX * i;
                      return Positioned(
                        left: (x - 16).clamp(0, w - 32),
                        child: SizedBox(
                          width: 32,
                          child: Text(
                            data.allLabels[i],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 8.5),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTooltip(double w, double h, double stepX, int maxVal) {
    final i = selectedIndex!;
    final x = stepX * i;
    final count = data.points[i].count;
    const topPad = 6.0, bottomPad = 6.0;
    final y = topPad + (1 - count / maxVal) * (h - topPad - bottomPad);

    return Positioned(
      left: (x - 30).clamp(0, w - 60),
      top: (y - 34).clamp(0.0, h),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF8E2DE2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$count Training${count == 1 ? '' : 's'}',
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<_ChartPoint> points;
  final int totalSlots;
  final int maxVal;
  final int? selected;

  _LineChartPainter({
    required this.points,
    required this.totalSlots,
    required this.maxVal,
    this.selected,
  });

  static const _topPad = 6.0;
  static const _bottomPad = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final effectiveHeight = size.height - _topPad - _bottomPad;

    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;
    for (final frac in [0.0, 0.5, 1.0]) {
      final y = _topPad + frac * effectiveHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.isEmpty) return;

    final stepX = totalSlots > 1 ? size.width / (totalSlots - 1) : size.width;

    Offset offsetFor(_ChartPoint p) {
      final x = stepX * p.slot;
      final y = _topPad + (1 - p.count / maxVal) * effectiveHeight;
      return Offset(x, y);
    }

    final linePaint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    if (points.length >= 2) {
      final path = Path();
      final fillPath = Path();
      for (var i = 0; i < points.length; i++) {
        final o = offsetFor(points[i]);
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
          fillPath.moveTo(o.dx, size.height);
          fillPath.lineTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
          fillPath.lineTo(o.dx, o.dy);
        }
      }
      final lastX = offsetFor(points.last).dx;
      fillPath.lineTo(lastX, size.height);
      fillPath.close();

      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, linePaint);
    }

    for (var i = 0; i < points.length; i++) {
      final o = offsetFor(points[i]);
      final isSelected = i == selected;
      canvas.drawCircle(
        o,
        isSelected ? 6 : 4,
        Paint()..color = isSelected ? Colors.white : Colors.cyanAccent,
      );
      if (isSelected) {
        canvas.drawCircle(
          o,
          6,
          Paint()
            ..color = Colors.cyanAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.selected != selected;
}