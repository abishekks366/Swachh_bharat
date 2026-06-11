// Main shell of the app after login.
// Hosts a BottomNavigationBar that switches between 5 tabs:
// Home (bin list) | Map | Analytics | Alerts | Settings
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/bin_provider.dart';
import '../../models/bin_model.dart';
import '../../core/theme/app_theme.dart';
import '../bin_detail/bin_detail_screen.dart';
import '../notifications/notifications_screen.dart';
import '../analytics/analytics_screen.dart';
import '../settings/settings_screen.dart';
import '../map/map_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0; // index of the active bottom-nav tab

  @override
  void initState() {
    super.initState();
    print('[Dashboard] initState called — loading bins');
    // Use microtask so the widget tree is fully built before calling Provider
    Future.microtask(() {
      context.read<BinProvider>().startRealtimeStream();
    });
  }

  @override
  void dispose() {
    // Stop the Firestore stream and ThingSpeak timer when the screen is removed
    context.read<BinProvider>().stopStreams();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Swachh Bharat'),
        backgroundColor: const Color(0xFF1A1A2E),
        automaticallyImplyLeading: false, // no back arrow on the main screen
        actions: [
          // Live / Cached badge — green when ThingSpeak data is flowing
          Consumer<BinProvider>(
            builder: (context, provider, _) => Container(
              margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: provider.isLiveData
                    ? const Color(0xFF27AE60).withOpacity(0.15)
                    : const Color(0xFFF39C12).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                // Pulsing status dot
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: provider.isLiveData
                        ? const Color(0xFF27AE60)
                        : const Color(0xFFF39C12),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  provider.isLiveData ? 'Live' : 'Cached',
                  style: TextStyle(
                    color: provider.isLiveData
                        ? const Color(0xFF27AE60)
                        : const Color(0xFFF39C12),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]),
            ),
          ),
          // WhatsApp quick-contact button
          IconButton(
            icon: const Icon(Icons.chat_outlined, color: Color(0xFF25D366)),
            tooltip: 'WhatsApp Support',
            onPressed: _openWhatsApp,
          ),
          // Quick-navigate to Alerts tab
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white70),
            onPressed: () => setState(() => _currentIndex = 3),
          ),
          // Manual refresh triggers a ThingSpeak sync
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () => context.read<BinProvider>().loadBins(),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Opens WhatsApp chat with the support number.
  // wa.me links work on both mobile (app) and web (web.whatsapp.com).
  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/917418563309');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp'),
            backgroundColor: Color(0xFF1A1A2E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Render the correct screen for the selected tab index
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        // Home — shows summary cards + scrollable bin list
        return Consumer<BinProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4FC3F7)),
              );
            }
            return RefreshIndicator(
              color: const Color(0xFF4FC3F7),
              onRefresh: provider.loadBins,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(provider),
                    const SizedBox(height: 20),
                    _buildSectionTitle('All Bins'),
                    const SizedBox(height: 10),
                    _buildBinList(provider.bins),
                  ],
                ),
              ),
            );
          },
        );
      case 1: return const MapScreen();
      case 2: return const AnalyticsScreen();
      case 3: return const NotificationsScreen();
      case 4: return const SettingsScreen();
      default:
        const labels = ['', 'Map', 'Analytics', '', 'Settings'];
        return Center(
          child: Text(
            '${labels[_currentIndex]} Coming Soon',
            style: const TextStyle(color: Colors.white54, fontSize: 16),
          ),
        );
    }
  }

  // ── Summary cards (Total / Full / Filling / Empty) ──────
  Widget _buildSummaryCards(BinProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 0.5)),
        const SizedBox(height: 10),
        Row(children: [
          _statCard('Total',   provider.totalBins.toString(),   Icons.delete_outline,            const Color(0xFF4FC3F7)),
          const SizedBox(width: 10),
          _statCard('Full',    provider.fullBins.toString(),    Icons.warning_amber_outlined,    AppTheme.fullColor),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _statCard('Filling', provider.fillingBins.toString(), Icons.hourglass_bottom_outlined, AppTheme.fillingColor),
          const SizedBox(width: 10),
          _statCard('Empty',   provider.emptyBins.toString(),   Icons.check_circle_outline,      AppTheme.emptyColor),
        ]),
      ],
    );
  }

  // Single coloured stat card widget
  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label,
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600));
  }

  // Non-scrollable list embedded inside the outer SingleChildScrollView
  Widget _buildBinList(List<BinModel> bins) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bins.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _buildBinCard(bins[index]),
    );
  }

  // Card showing bin ID, location, status badge, fill progress bar and last-emptied time
  Widget _buildBinCard(BinModel bin) {
    final color = bin.fillLevel >= 80
        ? AppTheme.fullColor
        : bin.fillLevel >= 50
            ? AppTheme.fillingColor
            : AppTheme.emptyColor;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BinDetailScreen(bin: bin)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(children: [
          // Top row: icon | bin info | status badge
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.delete_outline, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(bin.id,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  Text('${bin.location} · ${bin.zone}',
                      style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            // Coloured status pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(bin.status,
                  style: TextStyle(
                      color: color, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 10),
          // Fill progress bar + percentage label
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: bin.fillLevel / 100,
                  backgroundColor: Colors.white.withOpacity(0.06),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${bin.fillLevel.toInt()}%',
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 6),
          // Last-emptied timestamp
          Row(children: [
            const Icon(Icons.access_time, color: Colors.white24, size: 11),
            const SizedBox(width: 4),
            Text(_timeAgo(bin.lastEmptied),
                style: const TextStyle(color: Colors.white24, fontSize: 10)),
          ]),
        ]),
      ),
    );
  }

  // Convert a DateTime to a human-readable "X ago" string
  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return 'Emptied ${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return 'Emptied ${diff.inHours}h ago';
    return 'Emptied ${diff.inDays}d ago';
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.transparent,
        selectedItemColor: const Color(0xFF4FC3F7),
        unselectedItemColor: Colors.white24,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),         label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined),           label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined),     label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined),      label: 'Settings'),
        ],
      ),
    );
  }
}
