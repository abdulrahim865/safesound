import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safesound/providers/auth_provider.dart';
import 'package:safesound/services/alert_service.dart';
import 'package:safesound/services/audio_detection_service.dart';
import 'package:safesound/utils/app_colors.dart';

class ElderHomeScreen extends StatefulWidget {
  const ElderHomeScreen({super.key});

  @override
  State<ElderHomeScreen> createState() => _ElderHomeScreenState();
}

class _ElderHomeScreenState extends State<ElderHomeScreen>
    with SingleTickerProviderStateMixin {
  final AudioDetectionService _audioService = AudioDetectionService();
  final AlertService _alertService = AlertService();
  bool _isMonitoring = true;
  bool _isSosPressing = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _startMonitoring();
  }

  Future<void> _startMonitoring() async {
    try {
      _audioService.onAlertDetected = (type, confidence, dbLevel) {
        final auth = context.read<AuthProvider>();
        if (auth.user?.pairedWith != null) {
          _alertService.createAlert(
            elderUid: auth.user!.uid,
            guardianUid: auth.user!.pairedWith!,
            type: type,
            confidenceScore: confidence,
            soundLevelDb: dbLevel,
          );
        }
      };

      _audioService.onInactivityDetected = () {
        final auth = context.read<AuthProvider>();
        if (auth.user?.pairedWith != null) {
          _alertService.createAlert(
            elderUid: auth.user!.uid,
            guardianUid: auth.user!.pairedWith!,
            type: 'inactivity',
            confidenceScore: 1.0,
            soundLevelDb: null,
          );
        }
      };

      await _audioService.startMonitoring();
      setState(() => _isMonitoring = true);
    } catch (e) {
      debugPrint('[SafeSound] Error starting monitoring: $e');
    }
  }

  Future<void> _triggerSos() async {
    setState(() => _isSosPressing = true);

    final auth = context.read<AuthProvider>();
    if (auth.user?.pairedWith != null) {
      await _alertService.triggerSos(
        elderUid: auth.user!.uid,
        guardianUid: auth.user!.pairedWith!,
      );
    }

    if (mounted) {
      setState(() => _isSosPressing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SOS alert sent to your guardian!'),
          backgroundColor: AppColors.danger,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // App name & status
            const Text(
              'Safe Sound',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // Protection status card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'You are protected',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '24/7 sound monitoring active',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // SOS Button
            GestureDetector(
              onTap: _isSosPressing ? null : _triggerSos,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.sosRed,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.sosRed.withOpacity(
                            0.3 + (_pulseController.value * 0.2),
                          ),
                          blurRadius: 20 + (_pulseController.value * 20),
                          spreadRadius: 5 + (_pulseController.value * 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isSosPressing ? '...' : 'SOS',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                        const Text(
                          'Emergency',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Press for immediate help',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),

            const Spacer(),

            // Contacts button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/elder/contacts');
                  },
                  icon: const Icon(Icons.people),
                  label: const Text('Contacts'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
