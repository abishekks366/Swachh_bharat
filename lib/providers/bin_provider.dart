import 'package:flutter/material.dart';
import '../models/bin_model.dart';
import '../services/thingspeak_service.dart';

class BinProvider extends ChangeNotifier {
  List<BinModel> _bins = [];
  bool _isLoading = false;
  bool _isLiveData = false;
  String? _error;

  final ThingSpeakService _service = ThingSpeakService();

  List<BinModel> get bins      => _bins;
  bool get isLoading           => _isLoading;
  bool get isLiveData          => _isLiveData;
  String? get error            => _error;

  int get totalBins   => _bins.length;
  int get fullBins    => _bins.where((b) => b.fillLevel >= 80).length;
  int get fillingBins => _bins.where((b) => b.fillLevel >= 50 && b.fillLevel < 80).length;
  int get emptyBins   => _bins.where((b) => b.fillLevel < 50).length;

  // Dummy fallback bins (shown if ThingSpeak fails)
  final List<BinModel> _dummyBins = [
    BinModel(id: 'BIN-01', location: 'Main Gate',     zone: 'Zone A', fillLevel: 92, lastEmptied: DateTime.now().subtract(const Duration(hours: 2)),    alertEnabled: true),
    BinModel(id: 'BIN-02', location: 'Canteen',       zone: 'Zone A', fillLevel: 68, lastEmptied: DateTime.now().subtract(const Duration(hours: 5)),    alertEnabled: true),
    BinModel(id: 'BIN-03', location: 'Library',       zone: 'Zone B', fillLevel: 22, lastEmptied: DateTime.now().subtract(const Duration(hours: 1)),    alertEnabled: true),
    BinModel(id: 'BIN-04', location: 'CS Block',      zone: 'Zone B', fillLevel: 85, lastEmptied: DateTime.now().subtract(const Duration(hours: 8)),    alertEnabled: true),
    BinModel(id: 'BIN-05', location: 'Sports Ground', zone: 'Zone C', fillLevel: 45, lastEmptied: DateTime.now().subtract(const Duration(hours: 3)),    alertEnabled: false),
    BinModel(id: 'BIN-06', location: 'Parking Lot',   zone: 'Zone C', fillLevel: 78, lastEmptied: DateTime.now().subtract(const Duration(hours: 6)),    alertEnabled: true),
    BinModel(id: 'BIN-07', location: 'Admin Block',   zone: 'Zone A', fillLevel: 15, lastEmptied: DateTime.now().subtract(const Duration(minutes: 30)), alertEnabled: true),
    BinModel(id: 'BIN-08', location: 'Hostel A',      zone: 'Zone D', fillLevel: 95, lastEmptied: DateTime.now().subtract(const Duration(hours: 10)),   alertEnabled: true),
  ];

  Future<void> loadBins() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.fetchAllBins();

      // Check if we got real data (non-zero)
      final hasRealData = data.any((b) => (b['fillLevel'] as double) > 0);

      if (hasRealData) {
        // Use live ThingSpeak data for BIN-01 to BIN-04
        final livebins = data.map((d) => BinModel.fromJson(d)).toList();

        // Keep BIN-05 to BIN-08 as dummy
        final remaining = _dummyBins.where(
          (b) => !livebins.any((l) => l.id == b.id)
        ).toList();

        _bins = [...livebins, ...remaining];
        _isLiveData = true;
      } else {
        // ThingSpeak returned 0s — use dummy data
        _bins = _dummyBins;
        _isLiveData = false;
      }
    } catch (e) {
      // Network error — fallback to dummy
      _bins = _dummyBins;
      _isLiveData = false;
      _error = 'Failed to fetch live data. Showing cached data.';
    }

    _isLoading = false;
    notifyListeners();
  }
}