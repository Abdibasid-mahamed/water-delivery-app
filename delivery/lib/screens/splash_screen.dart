import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin/admin_auth_provider.dart';
import 'admin/admin_main_screen.dart';
import 'package:delivery/screens/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Artificial delay for splash screen
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Check for Admin Session
    final adminAuth = Provider.of<AdminAuthProvider>(context, listen: false);
    final isAdminLoggedIn = await adminAuth.tryAutoLogin();

    if (!mounted) return;

    if (isAdminLoggedIn) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const AdminMainScreen()));
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: const Color(0xFF006D5B),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon-ka oo leh animation yar (waa haddii aad rabto)
            Icon(Icons.water_drop, color: Colors.white, size: 100),
            SizedBox(height: 25),
            Text(
              "Water Delivery App",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 20),
            // Waxaan ku daray loading yar si uu u ekaado mid shaqaynaya
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
