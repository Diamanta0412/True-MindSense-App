import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  static const String boxName = 'mindSenseBox';

  int _days = 7; // filter: 7 or 30
  late Box _box;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _box = await Hive.openBox(boxName);
    if (mounted) setState(() {});
  }

  // Supports:
  // - timestampMs: int 
  // - timestamp: String ( current time)
  DateTime? _parseTimestamp(dynamic raw) {
    if (raw == null) return null;

    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }

    if (raw is String) {
      try {
        return DateTime.parse(raw.replaceFirst(' ', 'T'));
      } catch (_) {
        try {
          return DateFormat("yyyy-MM-dd HH:mm:ss.SSSSSS").parse(raw);
        } catch (_) {
          return null;
        }
      }
    }

    return null;
  }

  int _labelToScore(String label) {
    // the score must be stable order for chart Y axis
    // 0..3 (low->high)
    switch (label) {
      case 'Anxiety':
        return 0; // 😰
      case 'Depression':
        return 1; // 😔
      case 'Negative':
        return 2; // 😡
      case 'Positive':
        return 3; // 😊
      default:
        return 2; // unknown as Negative
    }
  }

  String _scoreToEmoji(double y) {
    final v = y.round().clamp(0, 3);
    switch (v) {
      case 0:
        return '😰'; // Anxiety
      case 1:
        return '😔'; // Depression
      case 2:
        return '😡'; // Negative
      case 3:
        return '😊'; // Positive
      default:
        return '😐';
    }
  }

  String _scoreToLabel(double y) {
    final v = y.round().clamp(0, 3);
    switch (v) {
      case 0:
        return 'Anxiety';
      case 1:
        return 'Depression';
      case 2:
        return 'Negative';
      case 3:
        return 'Positive';
      default:
        return '';
    }
  }

  List<Map<String, dynamic>> _readFiltered() {
    if (!Hive.isBoxOpen(boxName)) return [];

    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: _days));

    final items = <Map<String, dynamic>>[];

    for (final key in _box.keys) {
      final v = _box.get(key);
      if (v is Map) {
        final m = Map<String, dynamic>.from(v);

        final ts = _parseTimestamp(m['timestampMs'] ?? m['timestamp']);
        if (ts == null) continue;

        if (ts.isAfter(cutoff)) {
          m['_ts'] = ts;
          items.add(m);
        }
      }
    }

    items.sort((a, b) => (a['_ts'] as DateTime).compareTo(b['_ts'] as DateTime));
    return items;
  }

  /// Building a continuous list of dates for the selected window, so the line looks stable.
  List<DateTime> _buildDateAxis(int daysBack) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: daysBack - 1));

    return List.generate(daysBack, (i) {
      final d = start.add(Duration(days: i));
      return DateTime(d.year, d.month, d.day);
    });
  }

  /// For each day, calculating mood score (average) based on entries that day.
  /// If a day has no entry, it's kept as null
  Map<DateTime, double?> _dailyAverageScore(List<Map<String, dynamic>> entries) {
    final bucket = <DateTime, List<int>>{};

    for (final e in entries) {
      final ts = e['_ts'] as DateTime;
      final day = DateTime(ts.year, ts.month, ts.day);

      final label = (e['sentiment'] ?? '').toString();
      final score = _labelToScore(label);

      bucket.putIfAbsent(day, () => []);
      bucket[day]!.add(score);
    }

    final result = <DateTime, double?>{};
    for (final day in bucket.keys) {
      final list = bucket[day]!;
      if (list.isEmpty) {
        result[day] = null;
      } else {
        final avg = list.reduce((a, b) => a + b) / list.length;
        result[day] = avg;
      }
    }

    return result;
  }

  String _calculateTrend(List<FlSpot> spots) {
    // Trend based on first versuss last available point 

    final first = spots.first.y;
    final last = spots.last.y;

    final diff = last - first;

    if (diff >= 0.6) return 'Improving';
    if (diff <= -0.6) return 'Declining';
    return 'Stable';
  }

  Widget _buildTrendIndicator(String trend) {
    String emoji;
    IconData icon;

    switch (trend) {
      case 'Improving':
        emoji = '📈';
        icon = Icons.trending_up;
        break;
      case 'Declining':
        emoji = '📉';
        icon = Icons.trending_down;
        break;
      default:
        emoji = '➖';
        icon = Icons.trending_flat;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Mood Trend: ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            '$emoji $trend',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 6),
          Icon(icon),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReady = Hive.isBoxOpen(boxName);

    
    final filteredEntries = isReady ? _readFiltered() : <Map<String, dynamic>>[];

    // Building axis days and daily scores
    final axisDays = _buildDateAxis(_days);
    final dailyAvg = _dailyAverageScore(filteredEntries);

    // Building chart spots (skipping days with no data)
    final spots = <FlSpot>[];
    for (int i = 0; i < axisDays.length; i++) {
      final day = axisDays[i];
      final v = dailyAvg[day];
      if (v == null) continue;
      spots.add(FlSpot(i.toDouble(), v));
    }

    final trend = _calculateTrend(spots);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Trends'),
      ),
      body: !isReady
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('Show last:'),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('7 days'),
                        selected: _days == 7,
                        onSelected: (_) => setState(() => _days = 7),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('30 days'),
                        selected: _days == 30,
                        onSelected: (_) => setState(() => _days = 30),
                      ),
                      const Spacer(),
                      Text('${filteredEntries.length} check-ins'),
                    ],
                  ),

                  _buildTrendIndicator(trend),

                  const SizedBox(height: 8),

                  Expanded(
                    child: axisDays.isEmpty
                        ? const Center(child: Text('No data in this range yet.'))
                        : LineChart(
                            LineChartData(
                              minX: 0,
                              maxX: (axisDays.length - 1).toDouble(),
                              minY: 0,
                              maxY: 3,
                              gridData: const FlGridData(show: true),
                              titlesData: FlTitlesData(
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: (_days <= 7) ? 1 : 5,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= axisDays.length) {
                                        return const SizedBox.shrink();
                                      }
                                      final d = axisDays[idx];
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          DateFormat('MM/dd').format(d),
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // LEFT AXIS = EMOJI ONLY
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 36,
                                    getTitlesWidget: (value, meta) {
                                      if (value % 1 != 0) return const SizedBox.shrink();
                                      return Text(
                                        _scoreToEmoji(value),
                                        style: const TextStyle(fontSize: 14),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: true,
                                  barWidth: 3,
                                  dotData: const FlDotData(show: true),
                                ),
                              ],
                              lineTouchData: LineTouchData(
                                touchTooltipData: LineTouchTooltipData(
                                  getTooltipItems: (touchedSpots) {
                                    return touchedSpots.map((s) {
                                      final label = _scoreToLabel(s.y);
                                      final emoji = _scoreToEmoji(s.y);
                                      return LineTooltipItem(
                                        '$emoji $label',
                                        const TextStyle(fontWeight: FontWeight.w600),
                                      );
                                    }).toList();
                                  },
                                ),
                              ),

                            ),
                          ),
                  ),

                  const SizedBox(height: 12),

                  // Legend using emoji and label 
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: const [
                      _LegendItem(text: '😰 Anxiety'),
                      _LegendItem(text: '😔 Depression'),
                      _LegendItem(text: '😡 Negative'),
                      _LegendItem(text: '😊 Positive'),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String text;
  const _LegendItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    );
  }
}
