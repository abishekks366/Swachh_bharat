// Singleton service that monitors internet connectivity every 5 seconds
// by making a lightweight HEAD-style GET request to the ThingSpeak API.
//
// Why not use the 'connectivity_plus' package?
//   - connectivity_plus only checks if a network interface is UP (WiFi/mobile).
//   - It does NOT verify actual internet access — a device can be on WiFi
//     but the router may have no internet (captive portal, ISP down, etc.).
//   - Pinging ThingSpeak directly ensures we have real connectivity to the
//     same server the app depends on.
//
// How it works:
//   1. startMonitoring() starts a Timer that fires every 5 seconds.
//   2. Each tick calls _checkConnection() which attempts a GET to ThingSpeak.
//   3. On success  → emits `true`  on the connectivityStream (if previously offline).
//   4. On failure  → emits `false` on the connectivityStream (if previously online).
//   5. InternetWrapper listens to connectivityStream and shows/hides the overlay.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ConnectivityService {
  // Singleton pattern — one shared instance across the entire app
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  // Broadcast stream so multiple listeners (e.g. InternetWrapper + BinProvider)
  // can each react to connectivity changes independently
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _controller.stream;

  Timer? _timer;              // periodic 5-second check timer
  bool _isConnected = true;   // cached last-known state (assume online at start)

  // Start the periodic connectivity check.
  // Safe to call multiple times — cancels the previous timer first.
  void startMonitoring() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _checkConnection(),
    );
    // Run immediately so the UI doesn't wait 5 s for the first result
    _checkConnection();
  }

  // Attempts a GET request to ThingSpeak with a 3-second timeout.
  // Only emits a stream event when the connection STATE changes
  // (online→offline or offline→online) to avoid unnecessary UI rebuilds.
  Future<void> _checkConnection() async {
    try {
      final dio = Dio();
      await dio.get(
        'https://api.thingspeak.com',
        options: Options(
          sendTimeout:    const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      // Request succeeded → we are online
      if (!_isConnected) {
        // We were offline before — notify listeners we're back
        _isConnected = true;
        _controller.add(true);
      }
    } catch (_) {
      // Request failed (timeout, no network, DNS failure, etc.) → offline
      if (_isConnected) {
        // We were online before — notify listeners we lost connection
        _isConnected = false;
        _controller.add(false);
      }
    }
  }

  // Expose the cached connection state for synchronous reads
  // (used by InternetWrapper on initState before the first stream event)
  bool get isConnected => _isConnected;

  // Call this when the service is no longer needed to free resources
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
