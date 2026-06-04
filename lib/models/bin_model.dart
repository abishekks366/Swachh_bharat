class BinModel {
  final String id;
  final String location;
  final String zone;
  final double fillLevel;
  final DateTime lastEmptied;
  final bool alertEnabled;

  BinModel({
    required this.id,
    required this.location,
    required this.zone,
    required this.fillLevel,
    required this.lastEmptied,
    required this.alertEnabled,
  });

  String get status {
    if (fillLevel >= 80) return 'Full';
    if (fillLevel >= 50) return 'Filling';
    return 'Empty';
  }

  factory BinModel.fromJson(Map<String, dynamic> json) {
    return BinModel(
      id: json['id'],
      location: json['location'],
      zone: json['zone'],
      fillLevel: (json['fillLevel'] as num).toDouble(),
      lastEmptied: DateTime.parse(json['lastEmptied']),
      alertEnabled: json['alertEnabled'] ?? true,
    );
  }
}