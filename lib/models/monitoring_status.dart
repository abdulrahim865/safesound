class MonitoringStatus {
  final bool isSoundDetectionActive;
  final bool isSosDetectionActive;
  final bool isInactivityDetectionActive;
  final bool isVoiceCommandActive;
  final DateTime? lastActivityTime;
  final String? lastActivityType;
  final double? currentSoundLevel;
  final bool elderIsSafe;

  MonitoringStatus({
    this.isSoundDetectionActive = false,
    this.isSosDetectionActive = false,
    this.isInactivityDetectionActive = false,
    this.isVoiceCommandActive = false,
    this.lastActivityTime,
    this.lastActivityType,
    this.currentSoundLevel,
    this.elderIsSafe = true,
  });

  factory MonitoringStatus.fromMap(Map<String, dynamic> map) {
    return MonitoringStatus(
      isSoundDetectionActive: map['isSoundDetectionActive'] ?? false,
      isSosDetectionActive: map['isSosDetectionActive'] ?? false,
      isInactivityDetectionActive: map['isInactivityDetectionActive'] ?? false,
      isVoiceCommandActive: map['isVoiceCommandActive'] ?? false,
      lastActivityTime: map['lastActivityTime'] != null
          ? DateTime.tryParse(map['lastActivityTime'])
          : null,
      lastActivityType: map['lastActivityType'],
      currentSoundLevel: (map['currentSoundLevel'] as num?)?.toDouble(),
      elderIsSafe: map['elderIsSafe'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isSoundDetectionActive': isSoundDetectionActive,
      'isSosDetectionActive': isSosDetectionActive,
      'isInactivityDetectionActive': isInactivityDetectionActive,
      'isVoiceCommandActive': isVoiceCommandActive,
      'lastActivityTime': lastActivityTime?.toIso8601String(),
      'lastActivityType': lastActivityType,
      'currentSoundLevel': currentSoundLevel,
      'elderIsSafe': elderIsSafe,
    };
  }

  MonitoringStatus copyWith({
    bool? isSoundDetectionActive,
    bool? isSosDetectionActive,
    bool? isInactivityDetectionActive,
    bool? isVoiceCommandActive,
    DateTime? lastActivityTime,
    String? lastActivityType,
    double? currentSoundLevel,
    bool? elderIsSafe,
  }) {
    return MonitoringStatus(
      isSoundDetectionActive:
          isSoundDetectionActive ?? this.isSoundDetectionActive,
      isSosDetectionActive:
          isSosDetectionActive ?? this.isSosDetectionActive,
      isInactivityDetectionActive:
          isInactivityDetectionActive ?? this.isInactivityDetectionActive,
      isVoiceCommandActive:
          isVoiceCommandActive ?? this.isVoiceCommandActive,
      lastActivityTime: lastActivityTime ?? this.lastActivityTime,
      lastActivityType: lastActivityType ?? this.lastActivityType,
      currentSoundLevel: currentSoundLevel ?? this.currentSoundLevel,
      elderIsSafe: elderIsSafe ?? this.elderIsSafe,
    );
  }

  String get lastActivityTimeAgo {
    if (lastActivityTime == null) return 'No activity';
    final diff = DateTime.now().difference(lastActivityTime!);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
