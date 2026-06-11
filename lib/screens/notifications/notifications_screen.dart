// Notifications screen — displays a static list of today's and yesterday's
// bin alerts grouped by type (danger / warning / success).
// In a production build these would be fetched from Firestore.
import 'package:flutter/material.dart';

// Data model for a single notification entry
class NotificationItem {
  final String title;
  final String subtitle;
  final String time;
  final String type;   // 'danger' | 'warning' | 'success' | 'info'
  final String binId;
  final bool isRead;   // unread items show a blue dot badge

  NotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    required this.binId,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // ── Static alert data ──────────────────────────────────
  // TODO: replace with a Firestore stream of notification documents
  final List<NotificationItem> _todayAlerts = [
    NotificationItem(title: 'BIN-01 is Full!',       subtitle: 'Main Gate · Zone A · 92% full',       time: '9:30 AM', type: 'danger',  binId: 'BIN-01'),
    NotificationItem(title: 'BIN-08 Critical',        subtitle: 'Hostel A · Zone D · 95% full',        time: '8:55 AM', type: 'danger',  binId: 'BIN-08'),
    NotificationItem(title: 'BIN-04 Almost Full',     subtitle: 'CS Block · Zone B · 85% full',        time: '8:20 AM', type: 'warning', binId: 'BIN-04'),
    NotificationItem(title: 'BIN-03 Emptied',         subtitle: 'Library · Zone B · reset to 0%',      time: '7:45 AM', type: 'success', binId: 'BIN-03'),
    NotificationItem(title: 'BIN-02 Filling Fast',    subtitle: 'Canteen · Zone A · 68% full',         time: '7:10 AM', type: 'warning', binId: 'BIN-02', isRead: true),
  ];

  final List<NotificationItem> _yesterdayAlerts = [
    NotificationItem(title: 'BIN-06 Overflow Risk',  subtitle: 'Parking Lot · Zone C · 78%', time: '6:30 PM', type: 'warning', binId: 'BIN-06', isRead: true),
    NotificationItem(title: 'BIN-05 Emptied',         subtitle: 'Sports Ground · Zone C',      time: '4:00 PM', type: 'success', binId: 'BIN-05', isRead: true),
    NotificationItem(title: 'BIN-07 Emptied',         subtitle: 'Admin Block · Zone A',        time: '2:15 PM', type: 'success', binId: 'BIN-07', isRead: true),
    NotificationItem(title: 'BIN-01 Full Alert',      subtitle: 'Main Gate · Zone A · 91%',   time: '11:00 AM', type: 'danger', binId: 'BIN-01', isRead: true),
  ];

  // Badge count shown in the AppBar
  int get _unreadCount => _todayAlerts.where((n) => !n.isRead).length;

  // Map type string to the corresponding theme colour
  Color _typeColor(String type) {
    switch (type) {
      case 'danger':  return const Color(0xFFE74C3C);
      case 'warning': return const Color(0xFFF39C12);
      case 'success': return const Color(0xFF27AE60);
      default:        return const Color(0xFF4FC3F7);
    }
  }

  // Map type string to the corresponding icon
  IconData _typeIcon(String type) {
    switch (type) {
      case 'danger':  return Icons.warning_rounded;
      case 'warning': return Icons.info_outline_rounded;
      case 'success': return Icons.check_circle_outline_rounded;
      default:        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Alerts'),
        backgroundColor: const Color(0xFF1A1A2E),
        automaticallyImplyLeading: false,
        actions: [
          // Show unread count badge only when there are unread notifications
          if (_unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE74C3C).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_unreadCount new',
                style: const TextStyle(
                    color: Color(0xFFE74C3C),
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSummaryRow(),                                // Critical / Warning / Emptied chips
          const SizedBox(height: 20),
          _buildSectionHeader('Today', _todayAlerts.length),
          const SizedBox(height: 8),
          ..._todayAlerts.map((n) => _buildNotifCard(n)),
          const SizedBox(height: 20),
          _buildSectionHeader('Yesterday', _yesterdayAlerts.length),
          const SizedBox(height: 8),
          ..._yesterdayAlerts.map((n) => _buildNotifCard(n)),
        ],
      ),
    );
  }

  // Three summary chips showing counts for critical / warning / emptied today
  Widget _buildSummaryRow() {
    final danger  = _todayAlerts.where((n) => n.type == 'danger').length;
    final warning = _todayAlerts.where((n) => n.type == 'warning').length;
    final success = _todayAlerts.where((n) => n.type == 'success').length;

    return Row(children: [
      _summaryChip('Critical', danger,  const Color(0xFFE74C3C)),
      const SizedBox(width: 8),
      _summaryChip('Warning',  warning, const Color(0xFFF39C12)),
      const SizedBox(width: 8),
      _summaryChip('Emptied',  success, const Color(0xFF27AE60)),
    ]);
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Text('$count',
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(color: color.withOpacity(0.7), fontSize: 10)),
        ]),
      ),
    );
  }

  // Section header row with title and total count label
  Widget _buildSectionHeader(String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        Text('$count alerts',
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  // Individual notification card with a coloured left border for quick scanning
  Widget _buildNotifCard(NotificationItem item) {
    final color = _typeColor(item.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        // Left border strip acts as a visual type indicator
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          // Type icon in a tinted circle
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_typeIcon(item.type), color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(item.title,
                        style: TextStyle(
                            // Dim the title for already-read notifications
                            color: item.isRead ? Colors.white54 : Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                  // Blue unread dot on the right
                  if (!item.isRead)
                    Container(
                      width: 7, height: 7,
                      decoration: const BoxDecoration(
                          color: Color(0xFF4FC3F7), shape: BoxShape.circle),
                    ),
                ]),
                const SizedBox(height: 3),
                Text(item.subtitle,
                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 4),
                // Time and bin-ID badge on the same row
                Row(children: [
                  const Icon(Icons.access_time, size: 10, color: Colors.white24),
                  const SizedBox(width: 3),
                  Text(item.time,
                      style: const TextStyle(color: Colors.white24, fontSize: 10)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(item.binId,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 9)),
                  ),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
