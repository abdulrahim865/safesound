/// App-wide constants for SafeSound
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'SafeSound';
  static const String guardianAppName = 'SafeSound Guardian';
  static const String elderAppName = 'Safe Sound';
  static const String version = '1.0.0';

  // Firebase paths
  static const String usersCollection = 'users';
  static const String alertsCollection = 'alerts';
  static const String pairingsCollection = 'pairings';
  static const String elderProfilesCollection = 'elder_profiles';

  // Detection thresholds
  static const double fallSoundThresholdDb = 75.0;
  static const double inactivityThresholdDb = 30.0;
  static const int inactivityTimeoutMinutes = 2;
  static const int sosEscalationTimeoutSeconds = 60;
  static const double detectionRangeMeters = 10.0;

  // Audio config
  static const int sampleRate = 16000;
  static const int bufferSize = 4096;
  static const int mfccFeatures = 13;

  // Keywords for voice detection
  static const List<String> emergencyKeywords = [
    'help',
    'emergency',
    'fall',
    'accident',
    'save me',
    'call help',
  ];

  // Alert types
  static const String alertTypeFall = 'fall';
  static const String alertTypeVoice = 'voice_command';
  static const String alertTypeInactivity = 'inactivity';
  static const String alertTypeSos = 'sos';

  // Shared preferences keys
  static const String prefUserRole = 'user_role';
  static const String prefUserId = 'user_id';
  static const String prefPairingCode = 'pairing_code';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefAlertSoundEnabled = 'alert_sound_enabled';
  static const String prefVibrationEnabled = 'vibration_enabled';
  static const String prefQuietHoursEnabled = 'quiet_hours_enabled';
  static const String prefQuietHoursStart = 'quiet_hours_start';
  static const String prefQuietHoursEnd = 'quiet_hours_end';
  static const String prefMonitoringActive = 'monitoring_active';
}

/// User roles
enum UserRole { guardian, elder }
