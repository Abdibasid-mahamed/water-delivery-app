import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class MenuScreen extends StatelessWidget {
  final Function(int) onMenuItemSelected;

  const MenuScreen({super.key, required this.onMenuItemSelected});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B242D), Color(0xFF006D5B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Profile Section
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    final user = authProvider.currentUser;
                    return GestureDetector(
                      onTap: () {
                        onMenuItemSelected(4); // Switch to Profile Links
                        ZoomDrawer.of(context)!.close();
                      },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.white,
                              backgroundImage: user?.profileImage != null
                                  ? NetworkImage(user!.profileImage!.startsWith('http') 
                                      ? user.profileImage! 
                                      : "http://10.0.2.2:5000/${user.profileImage!.replaceAll('\\', '/')}") as ImageProvider
                                  : const AssetImage("images/lovew.webp"),
                              child: user == null
                                  ? const Icon(Icons.person, color: Color(0xFF006D5B))
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? "Guest",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.email ?? "Sign in to access",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 50),
                const Divider(color: Colors.white24, thickness: 1),
                const SizedBox(height: 20),

                // Menu Items
                _buildMenuItem(
                  icon: Icons.home_rounded,
                  title: "Home",
                  onTap: () {
                    onMenuItemSelected(0);
                    ZoomDrawer.of(context)!.close();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.shopping_cart_rounded,
                  title: "Orders",
                  onTap: () {
                    onMenuItemSelected(1);
                    ZoomDrawer.of(context)!.close();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.chat_bubble_rounded,
                  title: "Product",
                  onTap: () {
                    onMenuItemSelected(2);
                    ZoomDrawer.of(context)!.close();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.person_rounded,
                  title: "Order", // Keeping "Order" as per previous user request for this icon
                  onTap: () {
                    onMenuItemSelected(3);
                    ZoomDrawer.of(context)!.close();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.account_circle_rounded,
                  title: "Profile",
                  onTap: () {
                    onMenuItemSelected(4);
                    ZoomDrawer.of(context)!.close();
                  },
                ),

                const SizedBox(height: 20),
                const Divider(color: Color.fromARGB(60, 44, 216, 161), thickness: 1),
                const SizedBox(height: 20),

        

                const Spacer(),

                // Logout Button
                _buildMenuItem(
                  icon: Icons.logout_rounded,
                  title: "Logout",
                  onTap: () {
                    _showLogoutDialog(context);
                  },
                  iconColor: Colors.redAccent,
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? Colors.white,
              size: 26,
            ),
            const SizedBox(width: 20),
            Text(
              title,
              style: TextStyle(
                color: iconColor ?? Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle logout logic here
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              authProvider.logout();

              // Close the drawer and navigate to login screen
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
