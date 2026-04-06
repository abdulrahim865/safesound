import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

/// Handles push notifications via Firebase Cloud Messaging (FCM)
/// and local notifications for alerts.
class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Function(String alertType, String alertId)? onAlertNotificationTapped;

  /// Initialize notification channels and permissions
  Future<void> initialize() async {
    // Request permission
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true, // Important for emergency alerts
    );

    // Initialize local notifications
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: true,
    );

    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create high-priority notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'safesound_alerts',
      'SafeSound Alerts',
      description: 'Emergency alerts from SafeSound monitoring',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // Handle FCM messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessageTap);
  }

  /// Get FCM token for this device
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  /// Subscribe to topic for receiving alerts
  Future<void> subscribeToAlerts(String userId) async {
    await _fcm.subscribeToTopic('alerts_$userId');
  }

  /// Show a local notification for an emergency alert
  Future<void> showAlertNotification({
    required String title,
    required String body,
    required String alertId,
    required String alertType,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'safesound_alerts',
      'SafeSound Alerts',
      channelDescription: 'Emergency alerts from SafeSound monitoring',
      importance: Importance.max,
      priority: Priority.max,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    await _localNotifications.show(
      alertId.hashCode,
      title,
      body,
      const NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      payload: '$alertType|$alertId',
    );
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('[SafeSound] FCM foreground message: ${message.data}');
    final alertType = message.data['alertType'] ?? 'unknown';
    final alertId = message.data['alertId'] ?? '';

    showAlertNotification(
      title: message.notification?.title ?? 'SafeSound Alert',
      body: message.notification?.body ?? 'Emergency detected',
      alertId: alertId,
      alertType: alertType,
    );
  }

  void _handleBackgroundMessageTap(RemoteMessage message) {
    final alertType = message.data['alertType'] ?? 'unknown';
    final alertId = message.data['alertId'] ?? '';
    onAlertNotificationTapped?.call(alertType, alertId);
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.contains('|')) {
      final parts = payload.split('|');
      onAlertNotificationTapped?.call(parts[0], parts[1]);
    }
  }
}
