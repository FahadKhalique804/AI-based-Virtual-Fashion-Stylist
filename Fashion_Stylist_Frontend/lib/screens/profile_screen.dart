import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Receive user data passed from login
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final user = args?['user'] as Map<String, dynamic>?;

    final String userName = user?['U_Name'] as String? ?? 'User';
    final String userId = user?['U_id']?.toString() ?? '—';

    return Scaffold(
      backgroundColor: const Color(0xFFCDCCCC),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              color: const Color(0xFF2B2B2B),
              child: const Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 32),

            // Avatar
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey.shade300,
              child: const Icon(
                Icons.person,
                size: 70,
                color: Colors.grey,
              ),
              // You can later replace with: backgroundImage: AssetImage('assets/avatar11.png'),
            ),

            const SizedBox(height: 20),

            // Name
            Text(
              userName,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Color(0xFF110F0F),
              ),
            ),

            const SizedBox(height: 8),

            // User ID (optional – you can remove if not needed)
            Text(
              'User ID: $userId',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 40),

            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _buildMenuRow(
                    icon: Icons.auto_awesome,
                    title: 'Try on with AI',
                    onTap: () {
                      // TODO: navigate to wardrobe or try-on flow
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('AI Try-On – coming soon')),
                      );
                    },
                  ),
                  _buildMenuRow(
                    icon: Icons.checkroom,
                    title: 'Choose Wardrobe',
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/choose-wardrobe',
                        arguments: {'user': user},
                      );
                    },
                  ),
                  _buildMenuRow(
                    icon: Icons.description,
                    title: 'Terms of Service',
                    onTap: () {
                      // TODO: open terms page / dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Terms of Service')),
                      );
                    },
                  ),
                  _buildMenuRow(
                    icon: Icons.privacy_tip,
                    title: 'Privacy Policy',
                    onTap: () {
                      // TODO: open privacy page / dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Privacy Policy')),
                      );
                    },
                  ),
                  _buildMenuRow(
                    icon: Icons.logout,
                    title: 'Sign Out',
                    onTap: () {
                      // Clear any auth state if you have (shared_preferences, riverpod, etc.)
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/welcome',
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            Icon(
              icon,
              size: 40,
              color: Colors.black87,
            ),
            const SizedBox(width: 32),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF0E0808),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}