// Displays the timestamped collection history fetched from Firestore.
// Pull-to-refresh updates the list; a summary card shows the total count.
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import 'package:intl/intl.dart';

class CollectionHistoryScreen extends StatefulWidget {
  const CollectionHistoryScreen({super.key});

  @override
  State<CollectionHistoryScreen> createState() =>
      _CollectionHistoryScreenState();
}

class _CollectionHistoryScreenState extends State<CollectionHistoryScreen> {
  final FirestoreService _firestore = FirestoreService();
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory(); // fetch on first open
  }

  // Fetch the 50 most recent collection events from Firestore
  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final data = await _firestore.fetchCollectionHistory();
    setState(() {
      _history   = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Collection History'),
        backgroundColor: const Color(0xFF1A1A2E),
        actions: [
          // Manual refresh button in AppBar
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: _isLoading
          // Loading state
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4FC3F7)))
          : _history.isEmpty
              // Empty state with instructional icon
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, color: Colors.white24, size: 64),
                      SizedBox(height: 16),
                      Text('No collection history yet',
                          style: TextStyle(color: Colors.white38)),
                    ],
                  ),
                )
              // List with pull-to-refresh
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  color: const Color(0xFF4FC3F7),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    // +1 for the summary card at index 0
                    itemCount: _history.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) return _buildSummaryCard();
                      return _buildHistoryItem(_history[index - 1], index - 1);
                    },
                  ),
                ),
    );
  }

  // Pinned card at the top showing how many collections are recorded in total
  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: const Color(0xFF4FC3F7).withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF4FC3F7).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.delete_sweep_outlined,
              color: Color(0xFF4FC3F7), size: 24),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_history.length}',
              style: const TextStyle(
                  color: Color(0xFF4FC3F7),
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const Text('Total Collections',
              style: TextStyle(color: Colors.white38, fontSize: 12)),
        ]),
      ]),
    );
  }

  // A single collection event row showing bin ID, location, and formatted timestamp
  Widget _buildHistoryItem(Map<String, dynamic> item, int index) {
    // Parse the ISO 8601 collectedAt string; fall back to now on parse failure
    DateTime collectedAt;
    try {
      collectedAt = DateTime.parse(item['collectedAt']);
    } catch (_) {
      collectedAt = DateTime.now();
    }

    final formattedDate = DateFormat('dd MMM yyyy').format(collectedAt);
    final formattedTime = DateFormat('hh:mm a').format(collectedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        // Green check icon on the left
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF27AE60).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.check_circle_outline,
              color: Color(0xFF27AE60), size: 20),
        ),
        const SizedBox(width: 12),
        // Bin ID and location in the centre
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(item['binId'] ?? '',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
                '${item['location'] ?? ''} · ${item['zone'] ?? ''}',
                style: const TextStyle(
                    color: Colors.white38, fontSize: 11)),
          ]),
        ),
        // Date and time aligned to the right
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(formattedDate,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 11)),
          Text(formattedTime,
              style: const TextStyle(
                  color: Color(0xFF4FC3F7), fontSize: 11)),
        ]),
      ]),
    );
  }
}
