import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:safesound/utils/constants.dart';

/// Handles continuous audio monitoring, fall detection, voice command
/// recognition, and inactivity detection.
///
/// Architecture:
/// - Uses the device microphone via the `record` package
/// - Processes audio features (MFCCs) locally for privacy
/// - Integrates with Sherpa-ONNX for offline speech recognition
/// - TFLite model for fall sound classification
class AudioDetectionService extends ChangeNotifier {
  final AudioRecorder _recorder = AudioRecorder();

  bool _isMonitoring = false;
  bool get isMonitoring => _isMonitoring;

  double _currentSoundLevel = 0.0;
  double get currentSoundLevel => _currentSoundLevel;

  Timer? _inactivityTimer;
  DateTime? _lastSoundAboveThreshold;

  // Callbacks
  Function(String type, double confidence, double? dbLevel)? onAlertDetected;
  Function(String keyword)? onVoiceCommandDetected;
  Function()? onInactivityDetected;

  /// Start continuous audio monitoring
  Future<void> startMonitoring() async {
    if (_isMonitoring) return;

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      throw Exception('Microphone permission not granted');
    }

    _isMonitoring = true;
    notifyListeners();

    // Start amplitude monitoring for sound level detection
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: AppConstants.sampleRate,
        numChannels: 1,
      ),
    );

    stream.listen((data) {
      _processAudioChunk(data);
    });

    // Start inactivity timer
    _startInactivityMonitoring();

    debugPrint('[SafeSound] Audio monitoring started');
  }

  /// Stop monitoring
  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;

    await _recorder.stop();
    _inactivityTimer?.cancel();
    _isMonitoring = false;
    notifyListeners();

    debugPrint('[SafeSound] Audio monitoring stopped');
  }

  /// Process each audio chunk for detection
  void _processAudioChunk(List<int> audioData) {
    // Calculate RMS amplitude and convert to dB
    final rms = _calculateRms(audioData);
    _currentSoundLevel = _rmsToDb(rms);

    // ── Fall Detection ──
    // High-impact sounds above threshold indicate potential fall
    if (_currentSoundLevel > AppConstants.fallSoundThresholdDb) {
      _analyzeFallSound(audioData);
    }

    // ── Voice Command Detection ──
    // Pass audio to speech recognition pipeline
    _analyzeVoiceCommand(audioData);

    // ── Track activity for inactivity detection ──
    if (_currentSoundLevel > AppConstants.inactivityThresholdDb) {
      _lastSoundAboveThreshold = DateTime.now();
    }

    notifyListeners();
  }

  /// Calculate Root Mean Square of audio samples
  double _calculateRms(List<int> samples) {
    if (samples.isEmpty) return 0;
    double sumOfSquares = 0;
    for (int i = 0; i < samples.length - 1; i += 2) {
      // PCM 16-bit little-endian
      int sample = samples[i] | (samples[i + 1] << 8);
      if (sample > 32767) sample -= 65536; // signed
      sumOfSquares += sample * sample;
    }
    return sqrt(sumOfSquares / (samples.length / 2));
  }

  /// Convert RMS to decibels
  double _rmsToDb(double rms) {
    if (rms <= 0) return 0;
    // Reference: max 16-bit value = 32768
    return 20 * log(rms / 32768) / ln10 + 90; // Normalize to ~0-90 dB range
  }

  /// Analyze audio for fall-like impact sounds
  /// Uses CNN model via TFLite for classification
  void _analyzeFallSound(List<int> audioData) {
    // TODO: Integrate TFLite fall detection model
    // Steps:
    // 1. Extract MFCC features from audio chunk
    // 2. Feed into CNN model
    // 3. Get classification probability
    //
    // For now, use a simple heuristic: sudden spike > threshold
    // In production, this would use the trained model

    // Placeholder: signal potential fall if sound > 80 dB
    if (_currentSoundLevel > 80) {
      final confidence = min((_currentSoundLevel - 75) / 25, 1.0);
      onAlertDetected?.call(
        AppConstants.alertTypeFall,
        confidence,
        _currentSoundLevel,
      );
      debugPrint(
          '[SafeSound] Fall detected! Level: ${_currentSoundLevel.toStringAsFixed(1)} dB, Confidence: ${(confidence * 100).toStringAsFixed(0)}%');
    }
  }

  /// Analyze audio for emergency voice commands
  /// Uses Sherpa-ONNX for offline speech recognition
  void _analyzeVoiceCommand(List<int> audioData) {
    // TODO: Integrate Sherpa-ONNX speech recognition
    // Steps:
    // 1. Feed audio buffer to Sherpa-ONNX recognizer
    // 2. Get transcription result
    // 3. Check against emergency keywords
    //
    // Sherpa-ONNX runs entirely on-device for privacy
    // Model: Zipformer Transducer (INT8) for efficiency
    //
    // Example integration:
    // final recognizer = OnlineRecognizer(config);
    // recognizer.acceptWaveform(audioData);
    // final result = recognizer.getResult();
    // for (final keyword in AppConstants.emergencyKeywords) {
    //   if (result.text.toLowerCase().contains(keyword)) {
    //     onVoiceCommandDetected?.call(keyword);
    //   }
    // }
  }

  /// Monitor for prolonged inactivity (silence)
  void _startInactivityMonitoring() {
    _lastSoundAboveThreshold = DateTime.now();
    _inactivityTimer?.cancel();

    _inactivityTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_lastSoundAboveThreshold == null) return;

      final silenceDuration =
          DateTime.now().difference(_lastSoundAboveThreshold!);

      if (silenceDuration.inMinutes >= AppConstants.inactivityTimeoutMinutes) {
        onInactivityDetected?.call();
        debugPrint(
            '[SafeSound] Inactivity detected! Silent for ${silenceDuration.inMinutes} minutes');
        // Reset to avoid repeated alerts
        _lastSoundAboveThreshold = DateTime.now();
      }
    });
  }

  @override
  void dispose() {
    stopMonitoring();
    _inactivityTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }
}
