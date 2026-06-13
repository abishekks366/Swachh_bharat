// Full-screen overlay displayed by InternetWrapper when the device is offline.
// Fades in smoothly over the current screen using a FadeTransition (600 ms).
// Shows a wifi-off icon, descriptive message, animated red dots, and a
// "Checking connection..." status pill.
//
// This widget is purely visual — it does NOT attempt to reconnect.
// Reconnection detection is handled by ConnectivityService.
import 'package:flutter/material.dart';

class NoInternetOverlay extends StatefulWidget {
  const NoInternetOverlay({super.key});

  @override
  State<NoInternetOverlay> createState() => _NoInternetOverlayState();
}

class _NoInternetOverlayState extends State<NoInternetOverlay>
    with SingleTickerProviderStateMixin {
  // Controls the fade-in animation when the overlay appears
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    // Overlay fades in over 600 ms using an easeIn curve for a smooth appearance
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // Start fade-in as soon as the widget is inserted into the tree
    _controller.forward();
  }

  @override
  void dispose() {
    // Always dispose AnimationController to prevent memory leaks
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        // Solid dark background — same as the app's scaffold background color
        color: const Color(0xFF0F0F1A),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Wifi-off icon inside a circular red-bordered container
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1A1A2E),  // card background
                  border: Border.all(
                    color: const Color(0xFFE74C3C).withOpacity(0.4), // red border
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.wifi_off_rounded,
                    color: Color(0xFFE74C3C), // red — matches fullColor
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Primary message
              const Text(
                'No Internet Connection',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Secondary hint message
              const Text(
                'Please check your WiFi or\nmobile data and try again',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white54, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 32),

              // Three red pulsing dots with staggered animation durations
              _buildDots(),
              const SizedBox(height: 32),

              // Status pill at the bottom indicating the app is retrying
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Text(
                  '🔄 Checking connection...',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Builds a row of 3 animated red dots.
  // Each dot uses TweenAnimationBuilder with a different duration so they
  // pulse at slightly different rates, creating a staggered breathing effect.
  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.3, end: 1.0),
          // Each dot is 200 ms slower than the previous one for the stagger
          duration: Duration(milliseconds: 600 + (i * 200)),
          curve: Curves.easeInOut,
          builder: (_, value, __) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8, height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Opacity interpolates between 0.3 (dim) and 1.0 (bright)
              color: const Color(0xFFE74C3C).withOpacity(value),
            ),
          ),
        );
      }),
    );
  }
}
