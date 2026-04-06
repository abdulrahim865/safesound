import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:safesound/models/alert.dart';
import 'package:safesound/services/database_service.dart';
import 'package:safesound/services/notification_service.dart';
import 'package:safesound/utils/constants.dart';

/// Manages alert lifecycle: creation, escalation, and SOS protocol.
///
/// When an emergency is detected:
/// 1. Create alert in Firebase
/// 2. Send push notification to guardian
/// 3. Start 60-second escalation timer
/// 4. If not acknowledged, auto-escalate (SOS call/SMS)
class AlertService {
  final DatabaseService _db = DatabaseService();
  final NotificationService _notifications = NotificationService();

  Timer? _escalationTimer;

  /// Create and dispatch a new alert
  Future<String> createAlert({
    required String elderUid,
    required String guardianUid,
    required String type,
    required double? confidenceScore,
    required double? soundLevelDb,
    String? detectedKeyword,
  }) async {
    // Get elder's location
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      debugPrint('[SafeSound] Could not get location: $e');
    }

    final message = _buildAlertMessage(type, detectedKeyword, soundLevelDb);

    final alert = SafeSoundAlert(
      id: '', // Will be set by Firestore
      elderUid: elderUid,
      guardianUid: guardianUid,
      type: type,
      message: message,
      confidenceScore: confidenceScore,
      soundLevelDb: soundLevelDb,
      detectedKeyword: detectedKeyword,
      latitude: position?.latitude,
      longitude: position?.longitude,
      status: 'active',
      createdAt: DateTime.now(),
    );

    // Save to Firestore
    final alertId = await _db.createAlert(alert);

    // Send push notification to guardian
    await _notifications.showAlertNotification(
      title: _getAlertTitle(type),
      body: message,
      alertId: alertId,
      alertType: type,
    );

    // Start escalation timer
    _startEscalationTimer(alertId, elderUid, guardianUid);

    debugPrint('[SafeSound] Alert created: $type (ID: $alertId)');
    return alertId;
  }

  /// Trigger SOS manually from elder device
  Future<String> triggerSos({
    required String elderUid,
    required String guardianUid,
  }) async {
    return createAlert(
      elderUid: elderUid,
      guardianUid: guardianUid,
      type: AppConstants.alertTypeSos,
      confidenceScore: 1.0,
      soundLevelDb: null,
    );
  }

  /// Start 60-second escalation timer
  /// If guardian doesn't acknowledge within timeout, escalate
  void _startEscalationTimer(
      String alertId, String elderUid, String guardianUid) {
    _escalationTimer?.cancel();

    _escalationTimer = Timer(
      const Duration(seconds: AppConstants.sosEscalationTimeoutSeconds),
      () async {
        // Check if alert is still active
        // If yes, escalate
        await _db.escalateAlert(alertId);
        _triggerSosEscalation(elderUid);
        debugPrint('[SafeSound] Alert escalated! ID: $alertId');
      },
    );
  }

  /// Escalation: auto-call emergency contacts or send SMS
  void _triggerSosEscalation(String elderUid) async {
    // TODO: Implement SOS escalation
    // 1. Get elder's emergency contacts from profile
    // 2. Initiate phone call to first contact
    // 3. Send SMS with GPS coordinates to all contacts
    // 4. If configured, contact emergency services
    debugPrint(
        '[SafeSound] SOS Escalation triggered for elder: $elderUid');
  }

  /// Acknowledge an alert (guardian action)
  Future<void> acknowledgeAlert(String alertId) async {
    _escalationTimer?.cancel();
    await _db.acknowledgeAlert(alertId);
  }

  /// Resolve an alert (guardian confirms elder is safe)
  Future<void> resolveAlert(String alertId) async {
    await _db.resolveAlert(alertId);
  }

  String _getAlertTitle(String type) {
    switch (type) {
      case AppConstants.alertTypeFall:
        return '⚠️ Fall Detected!';
      case AppConstants.alertTypeVoice:
        return '🎙️ Distress Voice Detected!';
      case AppConstants.alertTypeInactivity:
        return '⏰ Inactivity Alert';
      case AppConstants.alertTypeSos:
        return '🆘 SOS Emergency!';
      default:
        return '🔔 SafeSound Alert';
    }
  }

  String _buildAlertMessage(
      String type, String? keyword, double? dbLevel) {
    switch (type) {
      case AppConstants.alertTypeFall:
        return 'A potential fall was detected (${dbLevel?.toStringAsFixed(0) ?? "?"} dB). Please check on your loved one immediately.';
      case AppConstants.alertTypeVoice:
        return 'Emergency keyword "${keyword ?? "HELP"}" was detected. Immediate attention needed.';
      case AppConstants.alertTypeInactivity:
        return 'No sound activity detected for ${AppConstants.inactivityTimeoutMinutes} minutes. Your loved one may need assistance.';
      case AppConstants.alertTypeSos:
        return 'SOS button was pressed! This is an emergency request for immediate help.';
      default:
        return 'An alert was triggered. Please check on your loved one.';
    }
  }

  void dispose() {
    _escalationTimer?.cancel();
  }
}
