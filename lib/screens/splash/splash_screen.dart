// First screen the user sees — plays a branded animation then navigates to Login.
// Uses four AnimationControllers to sequence background, logo, text, and loading dots.
import 'package:flutter/material.dart';
import '../login/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Each controller drives a separate animation layer
  late AnimationController _bgController;
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _dotController; // repeating loading dots

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide; // slides text up from below
  late Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();

    // Background fade — 1 s
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // Logo bounce-in — 1 s with elasticOut curve
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // Text slide-up and fade — 800 ms
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    // Loading dots oscillate between 0.3 and 1.0 opacity
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      lowerBound: 0.3,
      upperBound: 1.0,
    );

    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3), // start 30 % below
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );
    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    _startAnimations();
  }

  // Staggers each animation layer with short delays for a polished feel.
  // After ~3.5 s total the screen fades into LoginScreen.
  Future<void> _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _bgController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _textController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _dotController.repeat(reverse: true); // bounce loading dots forever
    await Future.delayed(const Duration(milliseconds: 2200));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const LoginScreen(),
          // Fade transition instead of the default slide
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Always dispose controllers to prevent memory leaks
    _bgController.dispose();
    _logoController.dispose();
    _textController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Dark gradient with a subtle green mid-stop (Swachh Bharat palette)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F0F1A),
              Color(0xFF0D1F0D),
              Color(0xFF0F0F1A),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // ── India flag colour strips — top edge ──
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(height: 4, color: const Color(0xFFFF9933)), // saffron
            ),
            Positioned(
              top: 4, left: 0, right: 0,
              child: Container(height: 4, color: Colors.white.withOpacity(0.15)), // white
            ),
            Positioned(
              top: 8, left: 0, right: 0,
              child: Container(height: 4, color: const Color(0xFF138808).withOpacity(0.8)), // green
            ),

            // ── India flag colour strips — bottom edge ──
            Positioned(
              bottom: 8, left: 0, right: 0,
              child: Container(height: 4, color: const Color(0xFF138808).withOpacity(0.8)),
            ),
            Positioned(
              bottom: 4, left: 0, right: 0,
              child: Container(height: 4, color: Colors.white.withOpacity(0.15)),
            ),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(height: 4, color: const Color(0xFFFF9933)),
            ),

            // ── Main centered content ────────────────
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ashoka-Chakra-inspired concentric rings around the bin icon
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer saffron ring
                          Container(
                            width: 130, height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFF9933).withOpacity(0.5),
                                width: 2,
                              ),
                            ),
                          ),
                          // Middle white ring
                          Container(
                            width: 110, height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                                width: 1,
                              ),
                            ),
                          ),
                          // Inner green ring
                          Container(
                            width: 90, height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF138808).withOpacity(0.1),
                              border: Border.all(
                                color: const Color(0xFF138808).withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                          ),
                          // Centre circle with bin emoji
                          Container(
                            width: 72, height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF1A1A2E),
                              border: Border.all(
                                color: const Color(0xFF4FC3F7).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Text('🗑️', style: TextStyle(fontSize: 30)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // App name in saffron + green with subtitle below
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(children: [
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Swachh ',
                                style: TextStyle(
                                  color: Color(0xFFFF9933),
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              TextSpan(
                                text: 'Bharat',
                                style: TextStyle(
                                  color: Color(0xFF138808),
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Smart Bin Monitoring System',
                          style: TextStyle(
                            color: Color(0xFF4FC3F7),
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Hindi tagline in a rounded pill container
                  FadeTransition(
                    opacity: _taglineFade,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.white.withOpacity(0.1)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '🇮🇳  एक कदम स्वच्छता की ओर',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Three coloured dots that pulse with a staggered delay
                  AnimatedBuilder(
                    animation: _dotController,
                    builder: (_, __) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _dot(const Color(0xFFFF9933), 0.0), // saffron
                          const SizedBox(width: 6),
                          _dot(Colors.white54, 0.2),
                          const SizedBox(width: 6),
                          _dot(const Color(0xFF138808), 0.4), // green
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Version label
                  FadeTransition(
                    opacity: _textFade,
                    child: const Text(
                      'v1.0.0',
                      style: TextStyle(color: Colors.white24, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build a single pulsing dot with staggered opacity based on [delay]
  Widget _dot(Color color, double delay) {
    final val = (_dotController.value - delay).clamp(0.0, 1.0);
    return Container(
      width: 8, height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(color.withOpacity(0.2), color, val),
      ),
    );
  }
}
