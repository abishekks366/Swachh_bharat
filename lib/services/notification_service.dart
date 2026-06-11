// Singleton wrapper around flutter_local_notifications.
// Handles Android notification channel setup, permission requests,
// and shows typed alerts (bin full, sync confirmation).
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart' show Color;

class NotificationService {
  // Singleton — one instance shared across the whole app
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Guard so initialize() is only executed once even if called multiple times
  bool _initialized = false;

  // Must be called before any show* method (done in main()).
  Future<void> initialize() async {
    if (_initialized) return;

    // Required by the timezone package for scheduling future notifications
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(
      initSettings,
      // Called when the user taps a notification while the app is running
      onDidReceiveNotificationResponse: (details) {
        print('[Notification] Tapped: ${details.payload}');
      },
    );

    // Request POST_NOTIFICATIONS permission on Android 13+ (API 33+).
    // The null-safe ?. call is a no-op on Web / iOS.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
    print('[Notification] Initialized');
  }

  // Show a high-priority alert when a bin reaches or exceeds 80 % capacity.
  // Uses BigTextStyle so the full message is visible in the notification shade.
  Future<void> showBinFullAlert({
    required String binId,
    required String location,
    required double fillLevel,
  }) async {
    await _plugin.show(
      binId.hashCode, // stable ID ensures duplicate alerts replace each other
      '🗑️ Bin Alert — $binId',
      '$location is ${fillLevel.toInt()}% full! Needs immediate collection.',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'bin_alerts',    // channel ID
          'Bin Alerts',    // channel name (shown in system settings)
          channelDescription: 'Alerts when bins are full or nearly full',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFFE74C3C), // red accent on notification icon
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation(
            '$location is ${fillLevel.toInt()}% full!\n\nImmediate collection required to prevent overflow.',
            htmlFormatBigText: false,
            contentTitle: '🗑️ Bin Alert — $binId',
            summaryText: 'Swachh Bharat',
          ),
        ),
      ),
      payload: binId, // passed to onDidReceiveNotificationResponse on tap
    );
  }

  // Low-priority confirmation after a successful ThingSpeak sync cycle
  Future<void> showSyncNotification(int updatedCount) async {
    await _plugin.show(
      999, // fixed ID so sync notifications always overwrite the previous one
      '🔄 Swachh Bharat Synced',
      '$updatedCount bins updated from IoT sensors',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sync_channel',
          'Sync Notifications',
          channelDescription: 'ThingSpeak sync updates',
          importance: Importance.low,
          priority: Priority.low,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // Dismiss the notification for a specific bin (e.g. after it is emptied)
  Future<void> cancelNotification(String binId) async {
    await _plugin.cancel(binId.hashCode);
  }

  // Dismiss all active notifications (e.g. on logout)
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
