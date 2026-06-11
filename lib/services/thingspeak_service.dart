// Handles all communication with the ThingSpeak IoT cloud platform.
// Each physical bin has its own ThingSpeak channel fed by an ESP32 + HC-SR04.
import 'package:dio/dio.dart';

class ThingSpeakService {
  final Dio _dio = Dio();

  // One entry per bin — channel ID, read API key, and metadata.
  // field2 on each channel stores the fill percentage calculated by the ESP32.
  final List<Map<String, String>> _channels = [
    {'id': '3264085', 'apiKey': 'Z94V6GVNYLW54VYF', 'binId': 'BIN-01', 'location': 'Main Gate', 'zone': 'Zone A'},
    {'id': '3287108', 'apiKey': 'VDJFI1BS6OZR9VQD', 'binId': 'BIN-02', 'location': 'Canteen',   'zone': 'Zone A'},
    {'id': '3287111', 'apiKey': 'YPFTN5KZ1QOV17DP', 'binId': 'BIN-03', 'location': 'Library',   'zone': 'Zone B'},
    {'id': '3287113', 'apiKey': '9RO6BLTSO105PPS3', 'binId': 'BIN-04', 'location': 'CS Block',  'zone': 'Zone B'},
  ];

  // Fetch the most recent fill level (%) for a single ThingSpeak channel.
  // Returns 0.0 on any error so the UI degrades gracefully.
  Future<double> fetchFillLevel(String channelId, String apiKey) async {
    try {
      final response = await _dio.get(
        'https://api.thingspeak.com/channels/$channelId/feeds/last.json',
        queryParameters: {'api_key': apiKey},
      );
      // field2 holds the fill percentage already calculated on the ESP32
      final value = response.data['field2'];
      if (value == null) return 0.0;
      final parsed = double.tryParse(value.toString()) ?? 0.0;
      // Clamp to a valid percentage range to guard against sensor noise
      return parsed.clamp(0.0, 100.0);
    } catch (e) {
      return 0.0;
    }
  }

  // Fetch the latest reading for all 4 configured bins in sequence.
  // Returns a list of maps that mirror the Firestore bin document shape.
  Future<List<Map<String, dynamic>>> fetchAllBins() async {
    final List<Map<String, dynamic>> result = [];

    for (final channel in _channels) {
      final fillLevel = await fetchFillLevel(
        channel['id']!,
        channel['apiKey']!,
      );
      result.add({
        'id':          channel['binId']!,
        'location':    channel['location']!,
        'zone':        channel['zone']!,
        'fillLevel':   fillLevel,
        // lastEmptied is a placeholder; the real value lives in Firestore
        'lastEmptied': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'alertEnabled': true,
      });
    }

    return result;
  }

  // Fetch the last 12 fill-level readings for the analytics line chart.
  // Pads with zeros if fewer than 12 entries are available.
  Future<List<double>> fetchHistory(String channelId, String apiKey) async {
    try {
      final response = await _dio.get(
        'https://api.thingspeak.com/channels/$channelId/feeds.json',
        queryParameters: {
          'api_key': apiKey,
          'results': 12, // request only the 12 most recent data points
        },
      );
      final feeds = (response.data['feeds'] as List).cast<dynamic>();
      final List<double> history = feeds.map<double>((f) {
        final raw = double.tryParse((f['field2'] ?? '').toString()) ?? 0.0;
        return raw.clamp(0.0, 100.0);
      }).toList();

      // Pad to exactly 12 entries so the chart always has a full X axis
      if (history.length < 12) {
        history.addAll(List.filled(12 - history.length, 0.0));
      }
      return history;
    } catch (e) {
      return List.filled(12, 0.0);
    }
  }
}
