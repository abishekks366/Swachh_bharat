// Data model representing a single smart bin.
// Instances are created from Firestore documents or ThingSpeak responses.
class BinModel {
  final String id;          // Unique bin identifier e.g. "BIN-01"
  final String location;    // Human-readable placement e.g. "Main Gate"
  final String zone;        // Campus zone grouping e.g. "Zone A"
  final double fillLevel;   // 0–100 % fill percentage from HC-SR04 sensor
  final DateTime lastEmptied; // Timestamp of the most recent collection
  final bool alertEnabled;  // Whether push alerts are active for this bin

  BinModel({
    required this.id,
    required this.location,
    required this.zone,
    required this.fillLevel,
    required this.lastEmptied,
    required this.alertEnabled,
  });

  // Derived status string used for colour-coding and display labels
  String get status {
    if (fillLevel >= 80) return 'Full';
    if (fillLevel >= 50) return 'Filling';
    return 'Empty';
  }

  // Construct a BinModel from a raw Firestore/API JSON map
  factory BinModel.fromJson(Map<String, dynamic> json) {
    return BinModel(
      id:           json['id'],
      location:     json['location'],
      zone:         json['zone'],
      fillLevel:    (json['fillLevel'] as num).toDouble(),
      lastEmptied:  DateTime.parse(json['lastEmptied']),
      alertEnabled: json['alertEnabled'] ?? true,
    );
  }
}
