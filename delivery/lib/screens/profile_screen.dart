import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/admin/admin_auth_provider.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'order_history_screen.dart';
import 'address_screen.dart';
import 'admin/admin_main_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFE9EDF0),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: SafeArea(
          child: Container(
            height: 70,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF006D5B), Color(0xFF00A68C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                "Profile",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF2F5F9), Color(0xFFDCE3EA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 25),

              // Profile Avatar with 3D effect
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.8),
                      offset: const Offset(-6, -6),
                      blurRadius: 10,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      offset: const Offset(6, 6),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: const Color(0xFF006D5B),
                  backgroundImage: authProvider.currentUser?.profileImage != null
                      ? NetworkImage(authProvider.currentUser!.profileImage!.startsWith('http') 
                          ? authProvider.currentUser!.profileImage! 
                          : "http://10.0.2.2:5000/${authProvider.currentUser!.profileImage!.replaceAll('\\', '/')}") as ImageProvider
                      : (authProvider.currentUser != null ? const AssetImage('images/lovew.webp') : null),
                  child: authProvider.currentUser == null
                      ? const Icon(Icons.person, size: 70, color: Colors.white)
                      : null,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                authProvider.currentUser?.name ?? "water delivery",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E2C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                authProvider.currentUser?.email ?? "Not logged in",
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              if (authProvider.currentUser?.address != null) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      authProvider.currentUser!.address,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 30),

 

              // Profile Menu Items
              _buildProfileItem(Icons.person_outline, "Edit Profile", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const EditProfileScreen()),
                );
              }),
              _buildProfileItem(Icons.location_on_outlined, "Addresses", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddressScreen()),
                );
              }),
              if (authProvider.isAdmin)
                _buildProfileItem(Icons.dashboard_customize_outlined, "Admin Panel", () async {
                  
                  // Sync session to AdminAuthProvider
                  if (authProvider.currentUser != null && authProvider.token != null) {
                   final adminAuth = Provider.of<AdminAuthProvider>(context, listen: false);
                   await adminAuth.setAdminSessionFromUser(
                     authProvider.currentUser!.toJson(), 
                     authProvider.token!
                   );
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AdminMainScreen()),
                  );
                }),
              _buildProfileItem(Icons.history, "Order History", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const OrderHistoryScreen()),
                );
              }),
             
             
              const SizedBox(height: 25),
              _buildProfileItem(Icons.logout, "Logout", () {
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                final orderProvider = Provider.of<OrderProvider>(context, listen: false);

                authProvider.logout();
                orderProvider.clearData();

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Successfully logged out"),
                    backgroundColor: const Color(0xFF006D5B),
                  ),
                );
              }, isRed: true),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // 3D-style List Item Widget
  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap,
      {bool isRed = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFE9EDF0),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.9),
              offset: const Offset(-5, -5),
              blurRadius: 10,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              offset: const Offset(5, 5),
              blurRadius: 10,
            ),
          ],
        ),
        child: ListTile(
          leading: Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isRed
                    ? [Colors.redAccent, Colors.red]
                    : [const Color(0xFF006D5B), const Color(0xFF00A68C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  offset: const Offset(3, 3),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isRed ? Colors.red[800] : const Color(0xFF1E1E2C),
            ),
          ),
          trailing:
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ),
      ),
    );
  }
}
