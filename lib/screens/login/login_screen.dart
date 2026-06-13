// Login screen with role toggle (Admin / Collector), animated entrance,
// and Firebase email/password authentication.
import 'package:flutter/material.dart';
import '../dashboard/dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firebase_auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading       = false;
  bool _showPassword    = false;
  String _selectedRole  = 'Admin';
  String? _errorMessage;

  // Fade + slide-up animation on screen open
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final FirebaseAuthService _authService = FirebaseAuthService();

  // Demo credentials shown in the hint card at the bottom
  final Map<String, Map<String, String>> _credentials = {
    'Admin':     {'email': 'admin@waste.com',     'password': 'admin123'},
    'Collector': {'email': 'collector@waste.com', 'password': 'collect123'},
  };

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1), // slide up from 10 % below
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _fadeController.forward(); // start entrance animation immediately
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _next() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Please enter your email');
      return;
    }
    setState(() {
      _showPassword = true;
      _errorMessage = null;
    });
  }

  // Validate inputs, call Firebase auth, then navigate to DashboardScreen.
  void _login() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = null; });

    try {
      await _authService.login(email, password);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const DashboardScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } catch (e) {
      // FirebaseAuthService throws a user-friendly string on failure
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── App logo ──────────────────────────────────────
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1A1A2E),
                      border: Border.all(
                        color: const Color(0xFF4FC3F7).withOpacity(0.4),
                        width: 2,
                      ),
                    ),
                    child: const Center(
                      child: Text('🗑️', style: TextStyle(fontSize: 32)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Swachh Bharat',
                    style: TextStyle(color: Colors.white, fontSize: 24,
                        fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  const Text('Sign in to continue',
                    style: TextStyle(color: Colors.white38, fontSize: 13)),
                  const SizedBox(height: 36),

                  // ── Login card ────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Login as',
                          style: TextStyle(color: Colors.white54, fontSize: 12,
                              letterSpacing: 0.5)),
                        const SizedBox(height: 8),

                        // ── Role toggle (Admin / Collector) ──────────
                        // Tapping a role clears the fields to avoid confusion
                        Row(
                          children: ['Admin', 'Collector'].map((role) {
                            final selected = _selectedRole == role;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _selectedRole = role;
                                  _errorMessage = null;
                                  _showPassword = false;
                                  _emailController.clear();
                                  _passwordController.clear();
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: EdgeInsets.only(
                                    right: role == 'Admin' ? 6 : 0,
                                    left:  role == 'Collector' ? 6 : 0,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF4FC3F7)
                                        : const Color(0xFF0F0F1A),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFF4FC3F7)
                                          : Colors.white12,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(role,
                                      style: TextStyle(
                                        color: selected
                                            ? const Color(0xFF0F0F1A)
                                            : Colors.white54,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      )),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // ── Email field ───────────────────────────────
                        if (!_showPassword) ...[
                          const Text('Email',
                            style: TextStyle(color: Colors.white54, fontSize: 12)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _next(),
                            decoration: InputDecoration(
                              // Show a role-appropriate placeholder
                              hintText: _selectedRole == 'Admin'
                                  ? 'admin@waste.com'
                                  : 'collector@waste.com',
                              hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                              prefixIcon: const Icon(Icons.email_outlined,
                                  color: Colors.white38, size: 18),
                              filled: true,
                              fillColor: const Color(0xFF0F0F1A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF4FC3F7)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                            ),
                          ),
                        ],

                        // ── Password field with show/hide toggle ──────
                        if (_showPassword) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Password',
                                style: TextStyle(color: Colors.white54, fontSize: 12)),
                              GestureDetector(
                                onTap: () => setState(() => _showPassword = false),
                                child: const Text('Change email',
                                  style: TextStyle(color: Color(0xFF4FC3F7), fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _login(),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              hintStyle: const TextStyle(color: Colors.white24),
                              prefixIcon: const Icon(Icons.lock_outline,
                                  color: Colors.white38, size: 18),
                              suffixIcon: GestureDetector(
                                onTap: () => setState(
                                        () => _obscurePassword = !_obscurePassword),
                                child: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white38, size: 18,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF0F0F1A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF4FC3F7)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                            ),
                          ),
                        ],

                        // ── Inline error message ──────────────────────
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 10),
                          Row(children: [
                            const Icon(Icons.error_outline,
                                color: Color(0xFFE74C3C), size: 14),
                            const SizedBox(width: 6),
                            Text(_errorMessage!,
                              style: const TextStyle(
                                  color: Color(0xFFE74C3C), fontSize: 12)),
                          ]),
                        ],

                        const SizedBox(height: 22),

                        // ── Submit button ─────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : (_showPassword ? _login : _next),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4FC3F7),
                              foregroundColor: const Color(0xFF0F0F1A),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20, height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF0F0F1A)))
                                : Text(_showPassword ? 'Login as $_selectedRole' : 'Next',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Demo credentials hint card ─────────────────────
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(children: [
                      const Text('Demo Credentials',
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                      const SizedBox(height: 4),
                      Text('Admin: admin@waste.com / admin123',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5), fontSize: 11)),
                      Text('Collector: collector@waste.com / collect123',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5), fontSize: 11)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
