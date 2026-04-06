class SafeSoundAlert {
  final String id;
  final String elderUid;
  final String guardianUid;
  final String type; // 'fall', 'voice_command', 'inactivity', 'sos'
  final String message;
  final double? confidenceScore;
  final double? soundLevelDb;
  final String? detectedKeyword;
  final double? latitude;
  final double? longitude;
  final String status; // 'active', 'acknowledged', 'resolved', 'escalated'
  final DateTime createdAt;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;

  SafeSoundAlert({
    required this.id,
    required this.elderUid,
    required this.guardianUid,
    required this.type,
    required this.message,
    this.confidenceScore,
    this.soundLevelDb,
    this.detectedKeyword,
    this.latitude,
    this.longitude,
    required this.status,
    required this.createdAt,
    this.acknowledgedAt,
    this.resolvedAt,
  });

  factory SafeSoundAlert.fromMap(Map<String, dynamic> map, String id) {
    return SafeSoundAlert(
      id: id,
      elderUid: map['elderUid'] ?? '',
      guardianUid: map['guardianUid'] ?? '',
      type: map['type'] ?? 'unknown',
      message: map['message'] ?? '',
      confidenceScore: (map['confidenceScore'] as num?)?.toDouble(),
      soundLevelDb: (map['soundLevelDb'] as num?)?.toDouble(),
      detectedKeyword: map['detectedKeyword'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      status: map['status'] ?? 'active',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      acknowledgedAt: map['acknowledgedAt'] != null
          ? DateTime.tryParse(map['acknowledgedAt'])
          : null,
      resolvedAt: map['resolvedAt'] != null
          ? DateTime.tryParse(map['resolvedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'elderUid': elderUid,
      'guardianUid': guardianUid,
      'type': type,
      'message': message,
      'confidenceScore': confidenceScore,
      'soundLevelDb': soundLevelDb,
      'detectedKeyword': detectedKeyword,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'acknowledgedAt': acknowledgedAt?.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
    };
  }

  String get typeLabel {
    switch (type) {
      case 'fall':
        return 'Fall Detected';
      case 'voice_command':
        return 'Voice Alert';
      case 'inactivity':
        return 'Inactivity Alert';
      case 'sos':
        return 'SOS Emergency';
      default:
        return 'Alert';
    }
  }

  String get typeIcon {
    switch (type) {
      case 'fall':
        return '⚠️';
      case 'voice_command':
        return '🎙️';
      case 'inactivity':
        return '⏰';
      case 'sos':
        return '🆘';
      default:
        return '🔔';
    }
  }

  bool get isActive => status == 'active';
  bool get isEscalated => status == 'escalated';
}
