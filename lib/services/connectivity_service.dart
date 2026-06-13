import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _controller.stream;

  Timer? _timer;
  bool _isConnected = true;

  void startMonitoring() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _checkConnection());
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    try {
      final dio = Dio();
      await dio.get('https://api.thingspeak.com',
          options: Options(sendTimeout: const Duration(seconds: 3),
              receiveTimeout: const Duration(seconds: 3)));
      if (!_isConnected) {
        _isConnected = true;
        _controller.add(true);
      }
    } catch (_) {
      if (_isConnected) {
        _isConnected = false;
        _controller.add(false);
      }
    }
  }

  bool get isConnected => _isConnected;

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}