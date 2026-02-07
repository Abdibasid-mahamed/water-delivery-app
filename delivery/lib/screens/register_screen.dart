import 'package:flutter/material.dart';

import '../widgets/custom_button.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';

import 'package:provider/provider.dart';

import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 10),
              TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 10),
              TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true),
              const SizedBox(height: 10),
              TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 10),
              TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address/Location')),
              const SizedBox(height: 25),
              CustomButton(
                text: auth.loading ? "Registering..." : "Register",
                onPressed: () async {
                  bool success = await auth.register(
                    nameController.text,
                    emailController.text,
                    passwordController.text,
                    phoneController.text,
                    addressController.text,
                  );

                  if (success) {
                    if (auth.currentUser != null) {
                      Provider.of<OrderProvider>(context, listen: false)
                          .setUserId(auth.currentUser!.id);
                    }
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Registration failed!")));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
