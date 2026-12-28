import 'package:flutter/material.dart';
import 'package:trip_share_app/screens/booking_details_screen.dart';
import 'package:trip_share_app/screens/joined_tours_screen.dart';
import 'package:trip_share_app/widgets/profile_summary.dart';
import 'package:trip_share_app/services/auth_service.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/widgets/login_dialog.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/glass.dart';

/// Body-only widget for embedding in HomeScreen nav tabs
class ProfileBody extends StatefulWidget {
  const ProfileBody({super.key});

  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  @override
  void initState() {
    super.initState();
    AuthService().addListener(_onUpdate);
    JoinedTourService().addListener(_onUpdate);
  }

  @override
  void dispose() {
    AuthService().removeListener(_onUpdate);
    JoinedTourService().removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    if (!auth.isLoggedIn) {
      return _buildLoggedOutView(context);
    }
    return _buildLoggedInView(context, auth);
  }

  Widget _buildLoggedOutView(BuildContext context) {
    return GlassMessage(
      icon: Icons.person_outline_rounded,
      title: 'Welcome to Ceylon Shared Tours',
      message:
          'Sign in to manage your bookings, chat with passengers, and more.',
      action: SizedBox(
        width: double.infinity,
        child: GlassButton(
          label: 'Sign In',
          icon: Icons.login_rounded,
          onPressed: () => LoginDialog.show(context),
        ),
      ),
    );
  }

  Widget _buildLoggedInView(BuildContext context, AuthService auth) {
    return ListView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        // Avatar & user info
        ProfileSummary(
          name: auth.userName,
          email: auth.userEmail,
          photoUrl: auth.photoUrl,
          trips: JoinedTourService().joinedTours,
          onOpenTrip: (tour) => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => BookingDetailsScreen(tour: tour)),
          ),
        ),
        const SizedBox(height: 18),
        _buildMenuItem(
          icon: Icons.person_outline,
          title: 'Edit Profile',
          onTap: () {},
        ),
        _buildMenuItem(
          icon: Icons.history,
          title: 'My Bookings',
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const JoinedToursScreen())),
        ),
        _buildMenuItem(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          onTap: () {},
        ),
        _buildMenuItem(
          icon: Icons.help_outline,
          title: 'Help & Support',
          onTap: () {},
        ),
        _buildMenuItem(icon: Icons.info_outline, title: 'About', onTap: () {}),
        const SizedBox(height: 16),
        // Logout button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('Log Out'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: DesignColors.textSecondary),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        // Clear bookings cache first
                        JoinedTourService().clearCache();
                        // Then logout
                        await AuthService().logout();
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Log Out',
                        style: TextStyle(color: DesignColors.error),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.logout_rounded, color: DesignColors.error),
            label: const Text(
              'Log Out',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: DesignColors.error,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: DesignColors.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      radius: 20,
      onTap: onTap,
      child: Row(
        children: [
          GlassIconTile(icon, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: DesignColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
