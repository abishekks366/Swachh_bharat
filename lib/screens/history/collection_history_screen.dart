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
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final data = await _firestore.fetchCollectionHistory();
    setState(() {
      _history = data;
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
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4FC3F7)))
          : _history.isEmpty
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
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  color: const Color(0xFF4FC3F7),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _history.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) return _buildSummaryCard();
                      return _buildHistoryItem(_history[index - 1], index - 1);
                    },
                  ),
                ),
    );
  }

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

  Widget _buildHistoryItem(Map<String, dynamic> item, int index) {
    DateTime collectedAt;
    try {
      collectedAt = DateTime.parse(item['collectedAt']);
    } catch (_) {
      collectedAt = DateTime.now();
    }

    final formattedDate =
        DateFormat('dd MMM yyyy').format(collectedAt);
    final formattedTime =
        DateFormat('hh:mm a').format(collectedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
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