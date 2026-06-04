import 'package:flutter/material.dart';
import '../models/bin_model.dart';
import '../services/thingspeak_service.dart';
import '../services/firestore_service.dart';

class BinProvider extends ChangeNotifier {
  List<BinModel> _bins = [];
  bool _isLoading = false;
  bool _isLiveData = false;
  String? _error;

  final ThingSpeakService  _thingspeak = ThingSpeakService();
  final FirestoreService   _firestore  = FirestoreService();

  List<BinModel> get bins      => _bins;
  bool get isLoading           => _isLoading;
  bool get isLiveData          => _isLiveData;
  String? get error            => _error;

  int get totalBins   => _bins.length;
  int get fullBins    => _bins.where((b) => b.fillLevel >= 80).length;
  int get fillingBins => _bins.where((b) => b.fillLevel >= 50 && b.fillLevel < 80).length;
  int get emptyBins   => _bins.where((b) => b.fillLevel < 50).length;

  Future<void> loadBins() async {
  print('[Provider] loadBins called');
  _isLoading = true;
  _error = null;
  notifyListeners();

  try {
    print('[Provider] Fetching from Firestore...');
    final firestoreBins = await _firestore.fetchBins();
    print('[Provider] Firestore returned ${firestoreBins.length} bins');

    print('[Provider] Fetching from ThingSpeak...');
    final liveData = await _thingspeak.fetchAllBins();
    print('[Provider] ThingSpeak returned ${liveData.length} items');

    final merged = firestoreBins.map((bin) {
      final live = liveData.firstWhere(
        (l) => l['id'] == bin.id,
        orElse: () => {},
      );
      if (live.isNotEmpty) {
        final liveLevel = (live['fillLevel'] as double);
        if (liveLevel > 0) {
          _firestore.updateFillLevel(bin.id, liveLevel);
          return BinModel(
            id:           bin.id,
            location:     bin.location,
            zone:         bin.zone,
            fillLevel:    liveLevel,
            lastEmptied:  bin.lastEmptied,
            alertEnabled: bin.alertEnabled,
          );
        }
      }
      return bin;
    }).toList();

    _bins = merged.isNotEmpty ? merged : firestoreBins;
    print('[Provider] Final bins count: ${_bins.length}');
    _isLiveData = liveData.any((b) => (b['fillLevel'] as double) > 0);

  } catch (e) {
    print('[Provider] ERROR: $e');
    _error = 'Failed to load data';
    _isLiveData = false;
  }

  _isLoading = false;
  notifyListeners();
}
   
  // Mark bin as emptied
  Future<void> markBinEmptied(String binId) async {
    await _firestore.markEmptied(binId);
    await loadBins();
  }

  // Toggle alert
  Future<void> toggleAlert(String binId, bool enabled) async {
    await _firestore.updateAlertEnabled(binId, enabled);
    final index = _bins.indexWhere((b) => b.id == binId);
    if (index != -1) {
      _bins[index] = BinModel(
        id:           _bins[index].id,
        location:     _bins[index].location,
        zone:         _bins[index].zone,
        fillLevel:    _bins[index].fillLevel,
        lastEmptied:  _bins[index].lastEmptied,
        alertEnabled: enabled,
      );
      notifyListeners();
    }
  }
}