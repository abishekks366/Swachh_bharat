import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/bin_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/firestore_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'Week';

  final Map<String, List<double>> _usageData = {
    'Week':  [65, 78, 55, 82, 90, 70, 60],
    'Month': [60, 72, 68, 85, 78, 90, 55, 65, 70, 88, 92, 75, 60, 58, 72, 80, 85, 78, 65, 70, 82, 88, 75, 62, 58, 70, 78, 85, 80, 72],
  };

  final Map<String, List<String>> _labels = {
    'Week':  ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'Month': List.generate(30, (i) => '${i + 1}'),
  };

  final List<Map<String, dynamic>> _zoneData = [
    {'zone': 'Zone A', 'percent': 0.78, 'color': const Color(0xFFE74C3C), 'bins': 3},
    {'zone': 'Zone B', 'percent': 0.54, 'color': const Color(0xFFF39C12), 'bins': 2},
    {'zone': 'Zone C', 'percent': 0.42, 'color': const Color(0xFF4FC3F7), 'bins': 2},
    {'zone': 'Zone D', 'percent': 0.95, 'color': const Color(0xFF9C27B0), 'bins': 1},
  ];

  List<double> get _currentData => _usageData[_selectedPeriod]!;
  List<String> get _currentLabels => _labels[_selectedPeriod]!;

  double get _avgFill => _currentData.reduce((a, b) => a + b) / _currentData.length;
  double get _peakFill => _currentData.reduce((a, b) => a > b ? a : b);
  String get _peakDay => _selectedPeriod == 'Week'
      ? _currentLabels[_currentData.indexOf(_peakFill)]
      : 'Day ${_currentLabels[_currentData.indexOf(_peakFill)]}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: const Color(0xFF1A1A2E),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.white70),
            onPressed: () async {
              final bins = context.read<BinProvider>().bins;
              final history = await FirestoreService().fetchCollectionHistory();
              await PdfService().generateAndShareReport(bins, history);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: 16),
            _buildStatCards(),
            const SizedBox(height: 16),
            _buildBarChart(),
            const SizedBox(height: 16),
            _buildZoneBreakdown(),
            const SizedBox(height: 16),
            _buildCollectionSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: ['Week', 'Month'].map((period) {
        final selected = _selectedPeriod == period;
        return GestureDetector(
          onTap: () => setState(() => _selectedPeriod = period),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF4FC3F7) : const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? const Color(0xFF4FC3F7) : Colors.white12,
              ),
            ),
            child: Text(period,
                style: TextStyle(
                    color: selected ? const Color(0xFF0F0F1A) : Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatCards() {
    return Row(children: [
      _miniStat('Avg Fill',  '${_avgFill.toStringAsFixed(1)}%', Icons.analytics_outlined,       const Color(0xFF4FC3F7)),
      const SizedBox(width: 10),
      _miniStat('Peak Fill', '${_peakFill.toInt()}%',           Icons.trending_up,               const Color(0xFFE74C3C)),
      const SizedBox(width: 10),
      _miniStat('Peak Day',  _peakDay,                          Icons.calendar_today_outlined,   const Color(0xFFF39C12)),
      const SizedBox(width: 10),
      _miniStat('CO₂ Saved', '12 kg',                           Icons.eco_outlined,              const Color(0xFF27AE60)),
    ]);
  }

  Widget _miniStat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white38, fontSize: 9)),
        ]),
      ),
    );
  }

  Widget _buildBarChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$_selectedPeriod Overview',
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3F7).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Avg Fill %',
                  style: TextStyle(color: Color(0xFF4FC3F7), fontSize: 10)),
            ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1A1A2E),
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      '${rod.toY.toInt()}%',
                      const TextStyle(color: Color(0xFF4FC3F7), fontSize: 11),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 25,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}%',
                          style: const TextStyle(color: Colors.white24, fontSize: 9)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= _currentLabels.length) return const SizedBox();
                        if (_selectedPeriod == 'Month' && i % 5 != 0) return const SizedBox();
                        return Text(_currentLabels[i],
                            style: const TextStyle(color: Colors.white24, fontSize: 9));
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.05),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: _currentData.asMap().entries.map((e) {
                  final isHigh = e.value >= 80;
                  final color = e.value >= 80
                      ? const Color(0xFFE74C3C)
                      : e.value >= 50
                          ? const Color(0xFFF39C12)
                          : const Color(0xFF4FC3F7);
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        color: color,
                        width: _selectedPeriod == 'Week' ? 18 : 6,
                        borderRadius: BorderRadius.circular(4),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 100,
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneBreakdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Zone Breakdown',
              style: TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ..._zoneData.map((z) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                                color: z['color'], shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(z['zone'],
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          const SizedBox(width: 6),
                          Text('(${z['bins']} bins)',
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 10)),
                        ]),
                        Text('${(z['percent'] * 100).toInt()}%',
                            style: TextStyle(
                                color: z['color'],
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: z['percent'],
                        backgroundColor: Colors.white.withOpacity(0.06),
                        valueColor: AlwaysStoppedAnimation<Color>(z['color']),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCollectionSummary() {
    final items = [
      {'label': 'Total Collections',  'value': '24',     'icon': Icons.delete_sweep_outlined,  'color': const Color(0xFF4FC3F7)},
      {'label': 'Overflow Incidents', 'value': '3',      'icon': Icons.warning_amber_outlined, 'color': const Color(0xFFE74C3C)},
      {'label': 'On-time Rate',       'value': '87.5%',  'icon': Icons.timer_outlined,         'color': const Color(0xFF27AE60)},
      {'label': 'Avg Response Time',  'value': '42 min', 'icon': Icons.speed_outlined,         'color': const Color(0xFFF39C12)},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Collection Summary',
              style: TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: items.map((item) {
              final color = item['color'] as Color;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.15)),
                ),
                child: Row(children: [
                  Icon(item['icon'] as IconData, color: color, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(item['value'] as String,
                            style: TextStyle(
                                color: color,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        Text(item['label'] as String,
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 9)),
                      ],
                    ),
                  ),
                ]),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}