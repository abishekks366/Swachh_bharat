// Abstracts all Firestore read/write operations.
// The rest of the app should only talk to Firestore through this class.
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bin_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Real-time stream ─────────────────────────────────────
  // Returns a Stream that emits a fresh List<BinModel> on every
  // Firestore write — used by BinProvider.startRealtimeStream().
  Stream<List<BinModel>> binsStream() {
    return _db.collection('bin').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // lastEmptied may be stored as a Firestore Timestamp, an ISO string,
        // or may be null — handle all three cases safely.
        DateTime lastEmptied;
        try {
          final raw = data['lastEmptied'];
          if (raw == null) {
            lastEmptied = DateTime.now();
          } else if (raw is String) {
            lastEmptied = DateTime.parse(raw);
          } else {
            lastEmptied = (raw as dynamic).toDate(); // Firestore Timestamp
          }
        } catch (_) {
          lastEmptied = DateTime.now();
        }
        return BinModel(
          id:           data['id'] ?? doc.id,
          location:     data['location'] ?? '',
          zone:         data['zone'] ?? '',
          fillLevel:    (data['fillLevel'] as num).toDouble(),
          lastEmptied:  lastEmptied,
          alertEnabled: data['alertEnabled'] ?? true,
        );
      }).toList();
    });
  }

  // ── One-shot fetch ───────────────────────────────────────
  // Useful when a single snapshot is enough (e.g. PDF report generation).
  Future<List<BinModel>> fetchBins() async {
    try {
      final snapshot = await _db.collection('bin').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        DateTime lastEmptied;
        try {
          final raw = data['lastEmptied'];
          if (raw == null) {
            lastEmptied = DateTime.now();
          } else if (raw is String) {
            lastEmptied = DateTime.parse(raw);
          } else {
            lastEmptied = (raw as dynamic).toDate();
          }
        } catch (_) {
          lastEmptied = DateTime.now();
        }
        return BinModel(
          id:           data['id'] ?? doc.id,
          location:     data['location'] ?? '',
          zone:         data['zone'] ?? '',
          fillLevel:    (data['fillLevel'] as num).toDouble(),
          lastEmptied:  lastEmptied,
          alertEnabled: data['alertEnabled'] ?? true,
        );
      }).toList();
    } catch (e) {
      print('[Firestore] fetchBins error: $e');
      return [];
    }
  }

  // Update only the fillLevel field — called after each ThingSpeak sync
  Future<void> updateFillLevel(String binId, double fillLevel) async {
    await _db.collection('bin').doc(binId).update({
      'fillLevel': fillLevel,
    });
  }

  // Reset fill level to 0 and record the collection timestamp
  Future<void> markEmptied(String binId) async {
    await _db.collection('bin').doc(binId).update({
      'fillLevel':   0,
      'lastEmptied': DateTime.now().toIso8601String(),
    });
  }

  // Add a timestamped entry to the collection_history collection so
  // collectors can review past activity in CollectionHistoryScreen.
  Future<void> addCollectionHistory(String binId) async {
    final bins = await fetchBins();
    final bin = bins.firstWhere(
      (b) => b.id == binId,
      orElse: () => BinModel(
        id: binId, location: '', zone: '',
        fillLevel: 0, lastEmptied: DateTime.now(), alertEnabled: true,
      ),
    );

    await _db.collection('collection_history').add({
      'binId':       binId,
      'location':    bin.location,
      'zone':        bin.zone,
      'collectedAt': DateTime.now().toIso8601String(),
      'timestamp':   FieldValue.serverTimestamp(), // for server-side ordering
    });
  }

  // Retrieve the 50 most recent collection events, newest first
  Future<List<Map<String, dynamic>>> fetchCollectionHistory() async {
    try {
      final snapshot = await _db
          .collection('collection_history')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => {
        ...doc.data(),
        'docId': doc.id, // expose the Firestore document ID for deletion
      }).toList();
    } catch (e) {
      print('[Firestore] history error: $e');
      return [];
    }
  }

  // Persist the per-bin alert toggle change made in BinDetailScreen
  Future<void> updateAlertEnabled(String binId, bool enabled) async {
    await _db.collection('bin').doc(binId).update({
      'alertEnabled': enabled,
    });
  }
}
