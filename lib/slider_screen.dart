import 'package:flutter/material.dart';

class SliderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Custom Drawer Header with fixed height and overflow protection
            Container(
              height: 180, // Reduced height to avoid overflow
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2E7D32),
                    Color(0xFF388E3C),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const CircleAvatar(
                      radius: 30, // Slightly reduced size
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person_rounded,
                        size: 36, // Adjusted size
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 12), // Reduced spacing
                    const Text(
                      'Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22, // Slightly reduced font size
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'Navigate your app',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13, // Reduced font size
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Menu Items - using Expanded to take remaining space
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                physics: const BouncingScrollPhysics(), // Smooth scrolling
                children: [
                  _buildMenuItem(
                    icon: Icons.home_rounded,
                    title: 'Home',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.devices_rounded,
                    title: 'Devices',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.analytics_rounded,
                    title: 'Analytics',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications_rounded,
                    title: 'Notifications',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  const Divider(
                    height: 24, // Reduced divider height
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                  ),
                  _buildMenuItem(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.help_rounded,
                    title: 'Help & Support',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.info_rounded,
                    title: 'About',
                    onTap: () {
                      Navigator.pop(context);
                      // Add navigation logic here
                    },
                  ),
                ],
              ),
            ),

            // Footer with sign out - wrapped in Container with specific constraints
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: InkWell(
                onTap: () {
                  // Add sign out logic
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF2E7D32).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: const Color(0xFF2E7D32),
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15, // Slightly reduced font size
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      dense: true, // Makes the ListTile more compact
      visualDensity: const VisualDensity(horizontal: 0, vertical: -1), // Reduces vertical height
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2), // Reduced vertical padding
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      hoverColor: const Color(0xFF2E7D32).withOpacity(0.05),
    );
  }
}
