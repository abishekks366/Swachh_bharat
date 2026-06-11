// Detail screen for a single bin.
// Shows an animated circular gauge, info cards, a 12-hour line chart,
// an alert toggle, and a "Mark as Emptied" confirmation button.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/bin_model.dart';
import '../../providers/bin_provider.dart';
import '../../core/theme/app_theme.dart';

class BinDetailScreen extends StatefulWidget {
  final BinModel bin;
  const BinDetailScreen({super.key, required this.bin});

  @override
  State<BinDetailScreen> createState() => _BinDetailScreenState();
}

class _BinDetailScreenState extends State<BinDetailScreen>
    with SingleTickerProviderStateMixin {
  // Drives the circular gauge fill animation on screen open
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnim;

  // Placeholder hourly data for the chart (6 AM → 5 PM, 12 readings)
  // TODO: replace with real ThingSpeak history via ThingSpeakService.fetchHistory()
  final List<double> _hourlyData = [12, 25, 38, 45, 52, 60, 68, 75, 80, 85, 88, 92];

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    // Animate from 0 → actual fill level over 1.2 s
    _gaugeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _gaugeController, curve: Curves.easeOut),
    );
    _gaugeController.forward();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    super.dispose();
  }

  // Returns the correct theme colour for the current fill level
  Color get _statusColor {
    if (widget.bin.fillLevel >= 80) return AppTheme.fullColor;
    if (widget.bin.fillLevel >= 50) return AppTheme.fillingColor;
    return AppTheme.emptyColor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: Text(widget.bin.id),
        backgroundColor: const Color(0xFF1A1A2E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Status badge in the AppBar so it's always visible while scrolling
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.bin.status,
              style: TextStyle(
                  color: _statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGaugeCard(),          // animated circular fill gauge
            const SizedBox(height: 16),
            _buildInfoCards(),          // location / zone / last-emptied row
            const SizedBox(height: 16),
            _buildChartCard(),          // 12-hour line chart
            const SizedBox(height: 16),
            _buildAlertToggle(),        // push-alert on/off switch
            const SizedBox(height: 16),
            _buildMarkEmptiedButton(),  // action button with confirmation dialog
          ],
        ),
      ),
    );
  }

  // Circular progress indicator that animates from 0 to fillLevel on open
  Widget _buildGaugeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _statusColor.withOpacity(0.2)),
      ),
      child: Column(children: [
        const Text('Fill Level',
            style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 0.5)),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _gaugeAnim,
          builder: (_, __) {
            final animatedLevel = widget.bin.fillLevel * _gaugeAnim.value;
            return SizedBox(
              height: 160,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox(
                  width: 160, height: 160,
                  child: CircularProgressIndicator(
                    value: animatedLevel / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.white.withOpacity(0.06),
                    valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                // Centre text: big percentage + status label below
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    '${animatedLevel.toInt()}%',
                    style: TextStyle(
                        color: _statusColor,
                        fontSize: 36,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(widget.bin.status,
                      style: TextStyle(
                          color: _statusColor.withOpacity(0.7), fontSize: 13)),
                ]),
              ]),
            );
          },
        ),
      ]),
    );
  }

  // Three equal-width info cards in a row
  Widget _buildInfoCards() {
    return Row(children: [
      _infoCard('Location',     widget.bin.location,              Icons.location_on_outlined, const Color(0xFF4FC3F7)),
      const SizedBox(width: 10),
      _infoCard('Zone',         widget.bin.zone,                  Icons.map_outlined,         const Color(0xFF9C27B0)),
      const SizedBox(width: 10),
      _infoCard('Last Emptied', _timeAgo(widget.bin.lastEmptied), Icons.access_time,          const Color(0xFF4CAF50)),
    ]);
  }

  Widget _infoCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ]),
      ),
    );
  }

  // Line chart showing fill % over the last 12 hours (6 AM – 5 PM)
  Widget _buildChartCard() {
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
            const Text('Fill History (Today)',
                style: TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            // Period label badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3F7).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('12h',
                  style: TextStyle(color: Color(0xFF4FC3F7), fontSize: 11)),
            ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false, // only horizontal grid lines
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.05),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, _) => Text(
                        '${value.toInt()}%',
                        style: const TextStyle(color: Colors.white24, fontSize: 9),
                      ),
                      interval: 25, // 0 / 25 / 50 / 75 / 100
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        // Map index 0–11 to hour labels 6a–5p
                        const hours = ['6a','7a','8a','9a','10a','11a','12p','1p','2p','3p','4p','5p'];
                        final i = value.toInt();
                        if (i < 0 || i >= hours.length) return const SizedBox();
                        return Text(hours[i],
                            style: const TextStyle(color: Colors.white24, fontSize: 8));
                      },
                      interval: 1,
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0, maxX: 11,
                minY: 0, maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: _hourlyData.asMap().entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    color: _statusColor,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    // Translucent gradient fill below the line
                    belowBarData: BarAreaData(
                      show: true,
                      color: _statusColor.withOpacity(0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Toggle switch that controls whether this bin sends push notifications
  Widget _buildAlertToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF4FC3F7).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.notifications_outlined,
              color: Color(0xFF4FC3F7), size: 18),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Overflow Alert',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            Text('Notify when bin exceeds 80%',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
          ]),
        ),
        Switch(
          value: widget.bin.alertEnabled,
          onChanged: (_) {}, // TODO: wire to BinProvider.toggleAlert()
          activeColor: const Color(0xFF4FC3F7),
        ),
      ]),
    );
  }

  // Confirmation dialog → calls BinProvider.markBinEmptied() on confirm
  Widget _buildMarkEmptiedButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF1A1A2E),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Mark as Emptied',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              content: Text(
                  'Confirm ${widget.bin.id} has been emptied?',
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.white38)),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF27AE60),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          );
          if (confirmed == true && mounted) {
            // Reset fill level in Firestore + log collection history
            await context.read<BinProvider>().markBinEmptied(widget.bin.id);
            if (mounted) Navigator.pop(context); // return to dashboard
          }
        },
        icon: const Icon(Icons.delete_sweep_outlined, size: 18),
        label: const Text('Mark as Emptied',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF27AE60),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
    );
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
