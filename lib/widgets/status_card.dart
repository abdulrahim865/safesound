import 'package:flutter/material.dart';
import 'package:safesound/utils/app_colors.dart';

/// Card showing safety status — "Joe is safe" or alert state
class StatusCard extends StatelessWidget {
  final String elderName;
  final bool isSafe;
  final String? statusMessage;

  const StatusCard({
    super.key,
    required this.elderName,
    required this.isSafe,
    this.statusMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSafe ? AppColors.chipGreen : AppColors.chipRed,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSafe
              ? AppColors.safe.withOpacity(0.3)
              : AppColors.danger.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSafe ? Icons.check_circle : Icons.warning_rounded,
            color: isSafe ? AppColors.safe : AppColors.danger,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSafe ? '$elderName is safe' : '$elderName needs attention',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: isSafe ? AppColors.safe : AppColors.danger,
                  ),
                ),
                if (statusMessage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    statusMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSafe
                          ? AppColors.safe.withOpacity(0.8)
                          : AppColors.danger.withOpacity(0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
