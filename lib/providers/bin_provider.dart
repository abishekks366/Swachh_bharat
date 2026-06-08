import 'package:flutter/material.dart';
import 'dart:async';
import '../models/bin_model.dart';
import '../services/thingspeak_service.dart';
import '../services/firestore_service.dart';

class BinProvider extends ChangeNotifier {
  List<BinModel> _bins = [];
  bool _isLoading = false;
  bool _isLiveData = false;
  String? _error;
  StreamSubscription? _firestoreSubscription;
  Timer? _thingspeakTimer;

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

  // Start real-time Firestore stream
  void startRealtimeStream() {
    print('[Provider] Starting Firestore real-time stream');
    _firestoreSubscription?.cancel();
    _firestoreSubscription = _firestore.binsStream().listen(
      (bins) {
        print('[Provider] Firestore stream update: ${bins.length} bins');
        _bins = bins;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        print('[Provider] Stream error: $e');
        _error = 'Stream error: $e';
        notifyListeners();
      },
    );

    // Also start ThingSpeak auto sync every 30 seconds
    startThingspeakAutoSync();
  }

  // Auto sync ThingSpeak → Firestore every 15 seconds
  void startThingspeakAutoSync() {
    _thingspeakTimer?.cancel();
    _thingspeakTimer = Timer.periodic(
      const Duration(seconds: 15), // ← match sensor interval
      (_) => _syncThingspeakToFirestore(),
    );
    _syncThingspeakToFirestore(); // run immediately
  }

  // Sync ThingSpeak data to Firestore
  Future<void> _syncThingspeakToFirestore() async {
    try {
      print('[Provider] Syncing ThingSpeak → Firestore');
      final liveData = await _thingspeak.fetchAllBins();
      final hasRealData = liveData.any((b) => (b['fillLevel'] as double) > 0);

      if (hasRealData) {
        for (final live in liveData) {
          final level = live['fillLevel'] as double;
          if (level > 0) {
            await _firestore.updateFillLevel(live['id'], level);
            print('[Provider] Updated ${live['id']} → $level%');
          }
        }
        _isLiveData = true;
        notifyListeners();
      }
    } catch (e) {
      print('[Provider] ThingSpeak sync error: $e');
    }
  }

  // Manual refresh
  Future<void> loadBins() async {
    _isLoading = true;
    notifyListeners();
    await _syncThingspeakToFirestore();
    _isLoading = false;
    notifyListeners();
  }

  // Mark bin as emptied
  Future<void> markBinEmptied(String binId) async {
    await _firestore.markEmptied(binId);
    await _firestore.addCollectionHistory(binId);
  }

  // Toggle alert
  Future<void> toggleAlert(String binId, bool enabled) async {
    await _firestore.updateAlertEnabled(binId, enabled);
  }

  void stopStreams() {
    _firestoreSubscription?.cancel();
    _thingspeakTimer?.cancel();
  }

  @override
  void dispose() {
    stopStreams();
    super.dispose();
  }
}