import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:safesound/models/alert.dart';
import 'package:safesound/models/elder_profile.dart';
import 'package:safesound/models/monitoring_status.dart';
import 'package:safesound/utils/constants.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  // ─── Elder Profile ───

  Future<void> saveElderProfile(ElderProfile profile) async {
    await _firestore
        .collection(AppConstants.elderProfilesCollection)
        .doc(profile.uid)
        .set(profile.toMap());
  }

  Future<ElderProfile?> getElderProfile(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.elderProfilesCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return ElderProfile.fromMap(doc.data()!, uid);
  }

  Stream<ElderProfile?> elderProfileStream(String uid) {
    return _firestore
        .collection(AppConstants.elderProfilesCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return ElderProfile.fromMap(doc.data()!, uid);
    });
  }

  // ─── Alerts ───

  Future<String> createAlert(SafeSoundAlert alert) async {
    final docRef = await _firestore
        .collection(AppConstants.alertsCollection)
        .add(alert.toMap());
    return docRef.id;
  }

  Future<void> acknowledgeAlert(String alertId) async {
    await _firestore
        .collection(AppConstants.alertsCollection)
        .doc(alertId)
        .update({
      'status': 'acknowledged',
      'acknowledgedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> resolveAlert(String alertId) async {
    await _firestore
        .collection(AppConstants.alertsCollection)
        .doc(alertId)
        .update({
      'status': 'resolved',
      'resolvedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> escalateAlert(String alertId) async {
    await _firestore
        .collection(AppConstants.alertsCollection)
        .doc(alertId)
        .update({'status': 'escalated'});
  }

  Stream<List<SafeSoundAlert>> alertsForGuardian(String guardianUid) {
    return _firestore
        .collection(AppConstants.alertsCollection)
        .where('guardianUid', isEqualTo: guardianUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SafeSoundAlert.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<SafeSoundAlert>> activeAlertsForGuardian(String guardianUid) {
    return _firestore
        .collection(AppConstants.alertsCollection)
        .where('guardianUid', isEqualTo: guardianUid)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SafeSoundAlert.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ─── Monitoring Status (Realtime DB for low-latency) ───

  Future<void> updateMonitoringStatus(
      String elderUid, MonitoringStatus status) async {
    await _rtdb.ref('monitoring/$elderUid').set(status.toMap());
  }

  Stream<MonitoringStatus> monitoringStatusStream(String elderUid) {
    return _rtdb.ref('monitoring/$elderUid').onValue.map((event) {
      if (event.snapshot.value == null) return MonitoringStatus();
      return MonitoringStatus.fromMap(
          Map<String, dynamic>.from(event.snapshot.value as Map));
    });
  }

  Future<void> updateLastActivity(String elderUid, String activityType) async {
    await _rtdb.ref('monitoring/$elderUid').update({
      'lastActivityTime': DateTime.now().toIso8601String(),
      'lastActivityType': activityType,
    });
  }

  // ─── Emergency Contacts ───

  Future<void> updateEmergencyContacts(
      String elderUid, List<String> contacts) async {
    await _firestore
        .collection(AppConstants.elderProfilesCollection)
        .doc(elderUid)
        .update({'emergencyContacts': contacts});
  }
}
