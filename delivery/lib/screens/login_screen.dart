import 'package:delivery/providers/auth_provider.dart';
import 'package:delivery/providers/order_provider.dart';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'register_screen.dart';

import 'home_screen.dart';

import '../widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  /// Function: Handle Login button press

  /// Waxaa sameeyay si looga fogaado 'argument_type_not_assignable' error

  void _handleLogin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fadlan buuxi dhamaan meelaha banaan!")),
      );

      return;
    }

    bool success = await auth.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      if (auth.currentUser != null) {
        Provider.of<OrderProvider>(context, listen: false)
            .setUserId(auth.currentUser!.id);
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage.isEmpty
              ? "Login failed! Hubi Email-kaaga iyo Password-kaaga"
              : auth.errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 100),

              const Text(
                "Welcome ",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text("Login to your account to continue"),

              const SizedBox(height: 40),

              // Email Input Field

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Password Input Field

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              // Login Button

              CustomButton(
                text: auth.loading ? "Logging in..." : "Login",
                onPressed: () {
                  if (!auth.loading) {
                    _handleLogin();
                  }
                },
              ),

              const SizedBox(height: 20),

              // Register Redirect

              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RegisterScreen()),
                ),
                child: const Text("Don't have an account? Register here"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
