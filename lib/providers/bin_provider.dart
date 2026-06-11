// Central state manager for all bin data (Provider pattern).
// Bridges ThingSpeak IoT data → Firestore → UI in real time.
import 'package:flutter/material.dart';
import 'dart:async';
import '../models/bin_model.dart';
import '../services/thingspeak_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class BinProvider extends ChangeNotifier {
  List<BinModel> _bins = [];
  bool _isLoading = false;
  bool _isLiveData = false; // true once ThingSpeak returns real sensor readings
  String? _error;

  StreamSubscription? _firestoreSubscription; // active Firestore listener
  Timer? _thingspeakTimer;                    // periodic ThingSpeak poll

  final ThingSpeakService   _thingspeak   = ThingSpeakService();
  final FirestoreService    _firestore    = FirestoreService();
  final NotificationService _notification = NotificationService();

  // ── Public getters consumed by the UI ──────────────────
  List<BinModel> get bins      => _bins;
  bool get isLoading           => _isLoading;
  bool get isLiveData          => _isLiveData;
  String? get error            => _error;

  // Computed bin-count getters for the dashboard summary cards
  int get totalBins   => _bins.length;
  int get fullBins    => _bins.where((b) => b.fillLevel >= 80).length;
  int get fillingBins => _bins.where((b) => b.fillLevel >= 50 && b.fillLevel < 80).length;
  int get emptyBins   => _bins.where((b) => b.fillLevel < 50).length;

  // ── Real-time Firestore stream ──────────────────────────
  // Listens for any document change in the 'bin' collection and
  // fires a notification if a bin just crossed the 80 % threshold.
  void startRealtimeStream() {
    print('[Provider] Starting Firestore real-time stream');
    _firestoreSubscription?.cancel(); // cancel any previous subscription first

    _firestoreSubscription = _firestore.binsStream().listen(
      (bins) {
        print('[Provider] Firestore stream update: ${bins.length} bins');

        // Only alert for bins that were NOT already full before this update
        for (final bin in bins) {
          final wasAlreadyFull = _bins.any(
            (b) => b.id == bin.id && b.fillLevel >= 80,
          );
          if (bin.fillLevel >= 80 && !wasAlreadyFull && bin.alertEnabled) {
            _notification.showBinFullAlert(
              binId: bin.id,
              location: bin.location ?? '',
              fillLevel: bin.fillLevel,
            );
          }
        }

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

    // Also kick off the ThingSpeak → Firestore sync loop
    startThingspeakAutoSync();
  }

  // ── ThingSpeak auto-sync ────────────────────────────────
  // Polls ThingSpeak every 15 s (matching the ESP32 upload interval)
  // and writes updated fill levels into Firestore, which in turn
  // triggers the stream above to refresh the UI.
  void startThingspeakAutoSync() {
    _thingspeakTimer?.cancel();
    _thingspeakTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _syncThingspeakToFirestore(),
    );
    _syncThingspeakToFirestore(); // run immediately so the UI doesn't wait 15 s
  }

  // Fetches latest readings from all ThingSpeak channels and
  // updates Firestore only for bins that have a non-zero reading.
  Future<void> _syncThingspeakToFirestore() async {
    try {
      print('[Provider] Syncing ThingSpeak → Firestore');
      final liveData = await _thingspeak.fetchAllBins();

      // If every reading is 0 the sensor may be offline — skip write
      final hasRealData = liveData.any((b) => (b['fillLevel'] as double) > 0);

      if (hasRealData) {
        int updatedCount = 0;
        for (final live in liveData) {
          final level = live['fillLevel'] as double;
          if (level > 0) {
            await _firestore.updateFillLevel(live['id'], level);
            updatedCount++;
            print('[Provider] Updated ${live['id']} → $level%');

            // Trigger an immediate push notification for full bins
            if (level >= 80) {
              await _notification.showBinFullAlert(
                binId: live['id'],
                location: live['location'] ?? '',
                fillLevel: level,
              );
            }
          }
        }

        if (updatedCount > 0) {
          _isLiveData = true; // show "Live" badge in the AppBar
          notifyListeners();
        }

        print('[Provider] ThingSpeak sync completed: $updatedCount bins updated');
      }
    } catch (e) {
      print('[Provider] ThingSpeak sync error: $e');
    }
  }

  // ── Manual pull-to-refresh ──────────────────────────────
  Future<void> loadBins() async {
    _isLoading = true;
    notifyListeners();
    await _syncThingspeakToFirestore();
    _isLoading = false;
    notifyListeners();
  }

  // Mark a bin as physically emptied — resets fill level to 0
  // and adds a timestamped record to the collection_history collection.
  Future<void> markBinEmptied(String binId) async {
    await _firestore.markEmptied(binId);
    await _firestore.addCollectionHistory(binId);
  }

  // Toggle whether push alerts are sent for a specific bin
  Future<void> toggleAlert(String binId, bool enabled) async {
    await _firestore.updateAlertEnabled(binId, enabled);
  }

  // Cancel subscriptions / timers when the provider is removed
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
