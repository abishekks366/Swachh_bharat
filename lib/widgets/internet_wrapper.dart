import 'package:flutter/material.dart';
import '../services/connectivity_service.dart';
import 'no_internet_overlay.dart';

class InternetWrapper extends StatefulWidget {
  final Widget child;
  const InternetWrapper({super.key, required this.child});

  @override
  State<InternetWrapper> createState() => _InternetWrapperState();
}

class _InternetWrapperState extends State<InternetWrapper> {
  bool _isConnected = true;
  final ConnectivityService _connectivity = ConnectivityService();

  @override
  void initState() {
    super.initState();
    _connectivity.startMonitoring();
    _connectivity.connectivityStream.listen((connected) {
      if (mounted) {
        setState(() => _isConnected = connected);
        if (connected) {
          _showReconnectedSnackbar();
        }
      }
    });
    _isConnected = _connectivity.isConnected;
  }

  void _showReconnectedSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(children: [
          Icon(Icons.wifi, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text('Back online! Syncing data...',
              style: TextStyle(color: Colors.white)),
        ]),
        backgroundColor: const Color(0xFF27AE60),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_isConnected)
          const Positioned.fill(child: NoInternetOverlay()),
      ],
    );
  }
}