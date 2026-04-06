import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safesound/models/monitoring_status.dart';
import 'package:safesound/providers/auth_provider.dart';
import 'package:safesound/services/database_service.dart';
import 'package:safesound/utils/app_colors.dart';
import 'package:safesound/widgets/gradient_header.dart';
import 'package:safesound/widgets/status_card.dart';
import 'package:url_launcher/url_launcher.dart';

class GuardianDashboard extends StatefulWidget {
  const GuardianDashboard({super.key});

  @override
  State<GuardianDashboard> createState() => _GuardianDashboardState();
}

class _GuardianDashboardState extends State<GuardianDashboard> {
  final DatabaseService _db = DatabaseService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final elderUid = user?.pairedWith;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          // Header
          GradientHeader(
            title: 'SafeSound Guardian',
            height: 130,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, color: Colors.white),
                      onPressed: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'SafeSound Guardian',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: elderUid == null
                ? _buildNoPairingState()
                : _buildMonitoringContent(elderUid),
          ),
        ],
      ),
    );
  }

  Widget _buildNoPairingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.link_off, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text(
              'No Elder Paired',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pair with an elder to start monitoring their safety.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/pairing'),
              icon: const Icon(Icons.link),
              label: const Text('Pair Now'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonitoringContent(String elderUid) {
    return StreamBuilder<MonitoringStatus>(
      stream: _db.monitoringStatusStream(elderUid),
      builder: (context, snapshot) {
        final status = snapshot.data ?? MonitoringStatus();

        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 8),

              // Safety status card
              StatusCard(
                elderName: 'Joe', // TODO: fetch elder name
                isSafe: status.elderIsSafe,
                statusMessage: status.elderIsSafe
                    ? 'All monitoring systems are active and functioning normally.'
                    : 'An alert has been triggered. Please check immediately.',
              ),

              const SizedBox(height: 8),

              // Elder info card
              _buildElderCard(elderUid),

              // Call button
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _callElder(),
                    icon: const Icon(Icons.call),
                    label: const Text('Call Joe'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),

              // Last Activity
              _buildSectionCard(
                title: 'Last Activity',
                icon: Icons.access_time,
                children: [
                  _buildActivityRow(
                    Icons.graphic_eq,
                    'Activity detected',
                    status.lastActivityTimeAgo,
                  ),
                ],
              ),

              // Monitoring Status
              _buildSectionCard(
                title: 'Monitoring Status',
                icon: Icons.monitor_heart,
                children: [
                  Row(
                    children: [
                      _buildStatusChip(
                        'Sound Detection',
                        status.isSoundDetectionActive,
                      ),
                      const SizedBox(width: 8),
                      _buildStatusChip(
                        'SOS Detection',
                        status.isSosDetectionActive,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildElderCard(String elderUid) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.person, size: 32, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Joe',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '82 years old',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActivityRow(IconData icon, String label, String time) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
        const Spacer(),
        Text(
          time,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.chipGreen : AppColors.chipRed,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: isActive ? AppColors.safe : AppColors.danger,
          ),
          const SizedBox(width: 4),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isActive ? AppColors.safe : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Menu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // User info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary.withOpacity(0.2),
                    child: const Icon(Icons.person, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Guardian',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Text(
                        'Primary Caregiver',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildDrawerItem(
              Icons.person_outline,
              "Joe's Profile",
              () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/guardian/elder-profile');
              },
            ),
            _buildDrawerItem(
              Icons.history,
              'Alert History',
              () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/guardian/alerts');
              },
            ),
            _buildDrawerItem(
              Icons.settings,
              'Settings',
              () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/guardian/settings');
              },
            ),

            const Spacer(),

            // Sign out
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().signOut();
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
                icon:
                    const Icon(Icons.logout, color: AppColors.danger, size: 20),
                label: const Text(
                  'Sign Out',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(label),
      onTap: onTap,
    );
  }

  Future<void> _callElder() async {
    // TODO: Get elder phone from profile
    final uri = Uri.parse('tel:+1234567890');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
