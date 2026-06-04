import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bin_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<BinModel>> fetchBins() async {
  try {
    print('[Firestore] Fetching bins from collection: bin');
    final snapshot = await _db.collection('bin').get();
    print('[Firestore] Got ${snapshot.docs.length} documents');
    
    final bins = snapshot.docs.map((doc) {
      print('[Firestore] Doc: ${doc.id} → ${doc.data()}');
      final data = doc.data();
      return BinModel(
        id:           data['id'] ?? doc.id,
        location:     data['location'] ?? '',
        zone:         data['zone'] ?? '',
        fillLevel:    (data['fillLevel'] as num).toDouble(),
        lastEmptied: data['lastEmptied'] == null
          ? DateTime.now()
          : data['lastEmptied'] is String
            ? DateTime.parse(data['lastEmptied'])
            : (data['lastEmptied'] as dynamic).toDate(),
        alertEnabled: data['alertEnabled'] ?? true,
      );
    }).toList();
    
    print('[Firestore] Parsed ${bins.length} bins');
    return bins;
  } catch (e) {
    print('[Firestore] ERROR: $e');
    return [];
  }
}

  Stream<List<BinModel>> binsStream() {
    return _db.collection('bin').snapshots().map((snapshot) { // ← 'bin'
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BinModel(
          id:           data['id'] ?? doc.id,
          location:     data['location'] ?? '',
          zone:         data['zone'] ?? '',
          fillLevel:    (data['fillLevel'] as num).toDouble(),
          lastEmptied:  DateTime.parse(data['lastEmptied']),
          alertEnabled: data['alertEnabled'] ?? true,
        );
      }).toList();
    });
  }

  Future<void> updateFillLevel(String binId, double fillLevel) async {
    await _db.collection('bin').doc(binId).update({ // ← 'bin'
      'fillLevel': fillLevel,
    });
  }

  Future<void> markEmptied(String binId) async {
    await _db.collection('bin').doc(binId).update({ // ← 'bin'
      'fillLevel':   0,
      'lastEmptied': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateAlertEnabled(String binId, bool enabled) async {
    await _db.collection('bin').doc(binId).update({ // ← 'bin'
      'alertEnabled': enabled,
    });
  }
}