// Wraps any child widget and overlays the NoInternetOverlay on top
// whenever the device loses internet connectivity.
//
// Used in main.dart's MaterialApp.builder so it covers EVERY screen:
//   builder: (context, child) => InternetWrapper(child: child!)
//
// Flow:
//   1. initState() starts ConnectivityService monitoring.
//   2. Listens to connectivityStream for true/false connection events.
//   3. When offline → Stack shows NoInternetOverlay over the child.
//   4. When back online → overlay is removed and a green snackbar appears.
import 'package:flutter/material.dart';
import '../services/connectivity_service.dart';
import 'no_internet_overlay.dart';

class InternetWrapper extends StatefulWidget {
  // The actual screen/widget to display underneath the overlay
  final Widget child;
  const InternetWrapper({super.key, required this.child});

  @override
  State<InternetWrapper> createState() => _InternetWrapperState();
}

class _InternetWrapperState extends State<InternetWrapper> {
  bool _isConnected = true; // optimistic default — assume online at start
  final ConnectivityService _connectivity = ConnectivityService();

  @override
  void initState() {
    super.initState();

    // Start the 5-second connectivity ping loop
    _connectivity.startMonitoring();

    // React to every connection change emitted by ConnectivityService
    _connectivity.connectivityStream.listen((connected) {
      if (mounted) {
        setState(() => _isConnected = connected);

        // Show a brief green snackbar when connectivity is restored
        if (connected) {
          _showReconnectedSnackbar();
        }
      }
    });

    // Sync the initial state synchronously (before the first stream event)
    _isConnected = _connectivity.isConnected;
  }

  // Green "Back online" snackbar shown once connection is restored.
  // Gives the user visual feedback that the app will resume syncing.
  void _showReconnectedSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(children: [
          Icon(Icons.wifi, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text('Back online! Syncing data...',
              style: TextStyle(color: Colors.white)),
        ]),
        backgroundColor: const Color(0xFF27AE60), // green — matches emptyColor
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
        // The real app screen (dashboard, login, etc.) is always rendered
        // underneath so state is preserved when connectivity drops/returns
        widget.child,

        // NoInternetOverlay slides in on top when offline.
        // Positioned.fill ensures it covers the full screen area.
        if (!_isConnected)
          const Positioned.fill(child: NoInternetOverlay()),
      ],
    );
  }
}
