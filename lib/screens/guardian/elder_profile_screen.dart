import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safesound/models/elder_profile.dart';
import 'package:safesound/providers/auth_provider.dart';
import 'package:safesound/services/database_service.dart';
import 'package:safesound/utils/app_colors.dart';
import 'package:safesound/widgets/gradient_header.dart';

class ElderProfileScreen extends StatelessWidget {
  const ElderProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final elderUid = auth.user?.pairedWith;

    if (elderUid == null) {
      return const Scaffold(
        body: Center(child: Text('No elder paired')),
      );
    }

    final db = DatabaseService();

    return Scaffold(
      body: StreamBuilder<ElderProfile?>(
        stream: db.elderProfileStream(elderUid),
        builder: (context, snapshot) {
          // Show demo data if no profile exists yet
          final profile = snapshot.data ??
              ElderProfile(
                uid: elderUid,
                name: 'Joe',
                age: 82,
                bloodType: 'O+',
                weightLbs: 175,
                height: '5\'9"',
                allergies: 'None',
                medicalConditions: [
                  'Type 2 Diabetes',
                  'Hypertension',
                  'Mild Arthritis',
                ],
                medications: [
                  Medication(
                    name: 'Lisinopril',
                    dosage: '10mg',
                    frequency: 'Daily',
                    times: ['8:00 AM'],
                  ),
                  Medication(
                    name: 'Metformin',
                    dosage: '500mg',
                    frequency: 'Twice daily',
                    times: ['8:00 AM', '8:00 PM'],
                  ),
                  Medication(
                    name: 'Aspirin',
                    dosage: '81mg',
                    frequency: 'Daily',
                    times: ['8:00 AM'],
                  ),
                ],
                emergencyContacts: [],
              );

          return Column(
            children: [
              // Profile header
              GradientHeader(
                title: profile.name,
                height: 200,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const SizedBox(width: 16),
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${profile.age} years old',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Health Information
                      _buildSectionHeader(
                          Icons.favorite_outline, 'Health Information'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildInfoChip(
                            'Blood Type',
                            profile.bloodType,
                            AppColors.chipRed,
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            'Weight',
                            '${profile.weightLbs.toInt()} lbs',
                            AppColors.chipBlue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildInfoChip(
                            'Height',
                            profile.height,
                            AppColors.background,
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            'Allergies',
                            profile.allergies,
                            AppColors.chipYellow,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Medical Conditions
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Medical Conditions',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile.medicalConditions.join(', '),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Medications
                      _buildSectionHeader(Icons.medication, 'Medications'),
                      const SizedBox(height: 12),
                      ...profile.medications
                          .map((med) => _buildMedicationCard(med)),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(String label, String value, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationCard(Medication med) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${med.dosage} \u2022 ${med.frequency}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.chipBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule, size: 14, color: AppColors.accent),
                const SizedBox(width: 4),
                Text(
                  med.times.join(' & '),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
