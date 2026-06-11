// Settings screen — persists user preferences with SharedPreferences,
// handles password change via Firebase, and provides logout.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/firebase_auth_service.dart';
import '../history/collection_history_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ── Preference values (defaults match _loadPrefs fallbacks) ──
  bool _pushNotifications      = true;
  bool _emailAlerts            = false;
  bool _autoRefresh            = true;
  double _alertThreshold       = 80;   // % at which to trigger a push alert
  String _selectedRefreshInterval = '30s';

  @override
  void initState() {
    super.initState();
    _loadPrefs(); // restore previously saved settings on screen open
  }

  // Read all stored preferences and update state
  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications       = prefs.getBool('push_notifications') ?? true;
      _emailAlerts             = prefs.getBool('email_alerts') ?? false;
      _autoRefresh             = prefs.getBool('auto_refresh') ?? true;
      _alertThreshold          = prefs.getDouble('alert_threshold') ?? 80;
      _selectedRefreshInterval = prefs.getString('refresh_interval') ?? '30s';
    });
  }

  // Persist the current in-memory state to SharedPreferences
  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_notifications', _pushNotifications);
    await prefs.setBool('email_alerts', _emailAlerts);
    await prefs.setBool('auto_refresh', _autoRefresh);
    await prefs.setDouble('alert_threshold', _alertThreshold);
    await prefs.setString('refresh_interval', _selectedRefreshInterval);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF1A1A2E),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(),          // logged-in user info
            const SizedBox(height: 20),
            _buildSectionLabel('Notifications'),
            _buildSettingsCard([
              // Toggle: enable/disable device push notifications
              _buildToggleTile(
                'Push Notifications',
                'Get alerts when bins are full',
                Icons.notifications_outlined,
                const Color(0xFF4FC3F7),
                _pushNotifications,
                (v) async {
                  setState(() => _pushNotifications = v);
                  await _savePrefs();
                  if (mounted) {
                    _showSnack(v
                        ? '🔔 Push notifications enabled'
                        : '🔕 Push notifications disabled');
                  }
                },
              ),
              _buildDivider(),
              // Toggle: daily email summary (prompts for email address on enable)
              _buildToggleTile(
                'Email Alerts',
                'Receive daily summary via email',
                Icons.email_outlined,
                const Color(0xFF9C27B0),
                _emailAlerts,
                (v) async {
                  if (v) {
                    final confirmed = await _showEmailDialog();
                    if (confirmed == true) {
                      setState(() => _emailAlerts = true);
                      await _savePrefs();
                      _showSnack('📧 Email alerts enabled');
                    }
                  } else {
                    setState(() => _emailAlerts = false);
                    await _savePrefs();
                    _showSnack('📧 Email alerts disabled');
                  }
                },
              ),
            ]),
            const SizedBox(height: 16),
            _buildSectionLabel('Alert Threshold'),
            _buildThresholdCard(), // slider controlling at what % alerts fire
            const SizedBox(height: 16),
            _buildSectionLabel('Data & Sync'),
            _buildSettingsCard([
              _buildToggleTile(
                'Auto Refresh',
                'Automatically fetch latest bin data',
                Icons.refresh,
                const Color(0xFF27AE60),
                _autoRefresh,
                (v) async {
                  setState(() => _autoRefresh = v);
                  await _savePrefs();
                  _showSnack(v ? '🔄 Auto refresh enabled' : '⏸ Auto refresh disabled');
                },
              ),
              _buildDivider(),
              _buildIntervalTile(), // dropdown for refresh interval
            ]),
            const SizedBox(height: 16),
            _buildSectionLabel('Account'),
            _buildSettingsCard([
              _buildTappableTile(
                'Change Password', '',
                Icons.lock_outline, const Color(0xFF4FC3F7),
                () => _showChangePasswordDialog(),
              ),
              _buildDivider(),
              // Navigate to the full collection history screen
              _buildTappableTile(
                'Collection History', '',
                Icons.history_outlined, const Color(0xFF27AE60),
                () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (_) => const CollectionHistoryScreen())),
              ),
              _buildDivider(),
              _buildTappableTile(
                'About App', 'v1.0.0',
                Icons.info_outline, Colors.white38,
                () => _showAboutDialog(),
              ),
            ]),
            const SizedBox(height: 16),
            _buildLogoutButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── Profile Card ──────────────────────────────────────────
  // Shows the logged-in user's avatar initial, name, email, and role badge.
  // TODO: populate dynamically from FirebaseAuthService.currentUser
  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF4FC3F7).withOpacity(0.2)),
      ),
      child: Row(children: [
        // Avatar circle with first-letter initial
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF4FC3F7).withOpacity(0.1),
            border: Border.all(
                color: const Color(0xFF4FC3F7).withOpacity(0.3), width: 2),
          ),
          child: const Center(
            child: Text('A',
                style: TextStyle(
                    color: Color(0xFF4FC3F7),
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Admin User',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              const Text('admin@waste.com',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
              const SizedBox(height: 6),
              // Role badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF4FC3F7).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Admin',
                    style: TextStyle(
                        color: Color(0xFF4FC3F7),
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  // ── Reusable Widgets ──────────────────────────────────────

  // Small uppercase section label above each card group
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w500)),
    );
  }

  // Rounded card container wrapping a list of setting tiles
  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(children: children),
    );
  }

  // A row with an icon, title/subtitle, and a Switch
  Widget _buildToggleTile(String title, String subtitle, IconData icon,
      Color color, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
            Text(subtitle,
                style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ]),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF4FC3F7),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ]),
    );
  }

  // A tappable row that navigates somewhere or opens a dialog
  Widget _buildTappableTile(String title, String trailing, IconData icon,
      Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
          if (trailing.isNotEmpty)
            Text(trailing,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: Colors.white24, size: 16),
        ]),
      ),
    );
  }

  // Slider card for the overflow-alert threshold (50–100 %)
  // Colour changes from green → amber → red as the threshold increases
  Widget _buildThresholdCard() {
    final color = _alertThreshold >= 80
        ? const Color(0xFFE74C3C)
        : _alertThreshold >= 60
            ? const Color(0xFFF39C12)
            : const Color(0xFF27AE60);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Alert when bin exceeds',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text('${_alertThreshold.toInt()}%',
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 10),
        // Themed slider so the active track and thumb match the threshold colour
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: Colors.white.withOpacity(0.08),
            thumbColor: color,
            overlayColor: color.withOpacity(0.1),
            trackHeight: 4,
          ),
          child: Slider(
            value: _alertThreshold,
            min: 50, max: 100, divisions: 10,
            onChanged: (v) => setState(() => _alertThreshold = v),
            onChangeEnd: (_) => _savePrefs(), // save only when drag ends
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
          Text('50%',  style: TextStyle(color: Colors.white24, fontSize: 10)),
          Text('75%',  style: TextStyle(color: Colors.white24, fontSize: 10)),
          Text('100%', style: TextStyle(color: Colors.white24, fontSize: 10)),
        ]),
      ]),
    );
  }

  // Dropdown tile for choosing how often the app polls for new data
  Widget _buildIntervalTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: const Color(0xFF27AE60).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.timer_outlined,
              color: Color(0xFF27AE60), size: 16),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Refresh Interval',
                style: TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
            Text('How often to fetch bin data',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
          ]),
        ),
        DropdownButton<String>(
          value: _selectedRefreshInterval,
          dropdownColor: const Color(0xFF1A1A2E),
          underline: const SizedBox(),
          style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 12),
          items: ['15s', '30s', '1m', '5m']
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (v) async {
            setState(() => _selectedRefreshInterval = v!);
            await _savePrefs();
            _showSnack('⏱ Refresh interval set to $v');
          },
        ),
      ]),
    );
  }

  // 1 px divider between setting tiles inside a card
  Widget _buildDivider() => Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.white.withOpacity(0.05));

  // Full-width outlined logout button at the bottom of the screen
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (_) => _buildConfirmDialog(
              'Logout',
              'Are you sure you want to logout?',
              'Logout',
              const Color(0xFFE74C3C),
            ),
          );
          if (confirmed == true && mounted) {
            await FirebaseAuthService().logout();
            // Remove all routes and go back to splash (which redirects to login)
            Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
          }
        },
        icon: const Icon(Icons.logout, size: 16, color: Color(0xFFE74C3C)),
        label: const Text('Logout',
            style: TextStyle(color: Color(0xFFE74C3C), fontSize: 14)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: const Color(0xFFE74C3C).withOpacity(0.3)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────

  // Ask for an email address before enabling email alerts
  Future<bool?> _showEmailDialog() {
    final controller = TextEditingController();
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Email Alerts',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Enter your email to receive daily bin summaries.',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'your@email.com',
              hintStyle: const TextStyle(color: Colors.white24),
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
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FC3F7),
              foregroundColor: const Color(0xFF0F0F1A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  // Three-field dialog: current password / new password / confirm password.
  // Validates that passwords match and meet minimum length before calling Firebase.
  void _showChangePasswordDialog() {
    final currentCtrl = TextEditingController();
    final newCtrl     = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure1 = true, obscure2 = true, obscure3 = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        // StatefulBuilder allows the obscure toggles to update inside the dialog
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Change Password',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            _passField('Current Password', currentCtrl, obscure1,
                () => setD(() => obscure1 = !obscure1)),
            const SizedBox(height: 10),
            _passField('New Password', newCtrl, obscure2,
                () => setD(() => obscure2 = !obscure2)),
            const SizedBox(height: 10),
            _passField('Confirm Password', confirmCtrl, obscure3,
                () => setD(() => obscure3 = !obscure3)),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (newCtrl.text != confirmCtrl.text) {
                  _showSnack('❌ Passwords do not match');
                  return;
                }
                if (newCtrl.text.length < 6) {
                  _showSnack('❌ Min 6 characters required');
                  return;
                }
                try {
                  await FirebaseAuthService().changePassword(
                    currentCtrl.text.trim(),
                    newCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  _showSnack('✅ Password changed successfully');
                } catch (e) {
                  _showSnack('❌ $e');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4FC3F7),
                foregroundColor: const Color(0xFF0F0F1A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  // Styled password text field with show/hide toggle
  Widget _passField(
      String hint, TextEditingController ctrl, bool obscure, VoidCallback toggle) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.white38, size: 16),
        suffixIcon: GestureDetector(
          onTap: toggle,
          child: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.white38, size: 16,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  // About dialog with tech-stack chips
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4FC3F7).withOpacity(0.1),
              border: Border.all(
                  color: const Color(0xFF4FC3F7).withOpacity(0.3), width: 2),
            ),
            child: const Center(
              child: Text('🗑️', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Swachh Bharat',
              style: TextStyle(
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Version 1.0.0',
              style: TextStyle(color: Color(0xFF4FC3F7), fontSize: 12)),
          const SizedBox(height: 12),
          const Text(
            'Smart Bin Monitoring System\nReal-time IoT waste level tracking\nbuilt with Flutter + ThingSpeak',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 16),
          // Tech-stack badge chips
          Wrap(spacing: 8, children: [
            _chipInfo('Flutter'),
            _chipInfo('ThingSpeak'),
            _chipInfo('ESP32'),
            _chipInfo('HC-SR04'),
          ]),
          const SizedBox(height: 16),
          const Text('Built for Academic Project',
              style: TextStyle(color: Colors.white24, fontSize: 10)),
        ]),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4FC3F7),
                foregroundColor: const Color(0xFF0F0F1A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }

  // Small rounded info chip (used in the About dialog)
  Widget _chipInfo(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4FC3F7).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF4FC3F7).withOpacity(0.2)),
      ),
      child: Text(label,
          style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 10)),
    );
  }

  // Generic confirm/cancel dialog used for logout (and other destructive actions)
  AlertDialog _buildConfirmDialog(
      String title, String message, String confirmText, Color color) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title,
          style: const TextStyle(color: Colors.white, fontSize: 16)),
      content: Text(message,
          style: const TextStyle(color: Colors.white54, fontSize: 13)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel',
              style: TextStyle(color: Colors.white38)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(confirmText),
        ),
      ],
    );
  }

  // Brief toast notification at the bottom of the screen
  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(color: Colors.white, fontSize: 13)),
        backgroundColor: const Color(0xFF1A1A2E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
