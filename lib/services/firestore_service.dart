import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bin_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Real-time stream of bins
  Stream<List<BinModel>> binsStream() {
    return _db.collection('bin').snapshots().map((snapshot) {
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
    });
  }

  // Fetch bins once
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

  // Update fill level
  Future<void> updateFillLevel(String binId, double fillLevel) async {
    await _db.collection('bin').doc(binId).update({
      'fillLevel': fillLevel,
    });
  }

  // Mark bin as emptied
  Future<void> markEmptied(String binId) async {
    await _db.collection('bin').doc(binId).update({
      'fillLevel':   0,
      'lastEmptied': DateTime.now().toIso8601String(),
    });
  }

  // Add collection history entry
  Future<void> addCollectionHistory(String binId) async {
    final bins = await fetchBins();
    final bin = bins.firstWhere((b) => b.id == binId,
        orElse: () => BinModel(
            id: binId, location: '', zone: '',
            fillLevel: 0, lastEmptied: DateTime.now(), alertEnabled: true));

    await _db.collection('collection_history').add({
      'binId':       binId,
      'location':    bin.location,
      'zone':        bin.zone,
      'collectedAt': DateTime.now().toIso8601String(),
      'timestamp':   FieldValue.serverTimestamp(),
    });
  }

  // Fetch collection history
  Future<List<Map<String, dynamic>>> fetchCollectionHistory() async {
    try {
      final snapshot = await _db
          .collection('collection_history')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => {
        ...doc.data(),
        'docId': doc.id,
      }).toList();
    } catch (e) {
      print('[Firestore] history error: $e');
      return [];
    }
  }

  // Update alert toggle
  Future<void> updateAlertEnabled(String binId, bool enabled) async {
    await _db.collection('bin').doc(binId).update({
      'alertEnabled': enabled,
    });
  }
}