import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser != null) {
      _nameController.text = authProvider.currentUser!.name;
      _phoneController.text = authProvider.currentUser!.phone;
      _addressController.text = authProvider.currentUser!.address;

      // Handle profile image if needed, but we don't download it to file here, just show URL in build
      // However, we can't easily set _imageFile from URL. Widget handles that distinction.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      bool success = await authProvider.updateUserProfile(
        name: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        imageFile: _imageFile
      );
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated successfully"),
            backgroundColor: Color(0xFF006D5B),
          ),
        );
        Navigator.pop(context); // Go back to profile screen
      } else if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage.isNotEmpty ? authProvider.errorMessage : "Update failed"),
             backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Edit Profile", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Profile Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (user?.profileImage != null && user!.profileImage!.isNotEmpty
                              // Assuming profileImage is a full URL or relative path. 
                              // Since we are running on emulator, localhost details matter.
                              // Ideally backend returns full URL or we prepend baseUrl.
                              // For now, let's assume we need to prepend if it doesn't start with http
                              ? NetworkImage(user.profileImage!.startsWith('http') 
                                  ? user.profileImage! 
                                  : "http://10.0.2.2:5000/${user.profileImage}")
                              : const AssetImage('images/lovew.webp')) as ImageProvider,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: const Color(0xFF006D5B),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              
              TextFormField(
                controller: _nameController,
                decoration: _buildInputDecoration("Full Name", Icons.person),
                validator: (value) => value == null || value.isEmpty ? "Please enter your name" : null,
              ),
              const SizedBox(height: 20),
               TextFormField(
                controller: _phoneController,
                decoration: _buildInputDecoration("Phone Number", Icons.phone),
                validator: (value) => value == null || value.isEmpty ? "Please enter your phone" : null,
              ),
              const SizedBox(height: 20),
               TextFormField(
                controller: _addressController,
                decoration: _buildInputDecoration("Address", Icons.location_on),
                validator: (value) => value == null || value.isEmpty ? "Please enter your address" : null,
              ),

              const SizedBox(height: 40),
               authProvider.loading
              ? const CircularProgressIndicator()
              : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006D5B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF006D5B)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFF006D5B), width: 2),
      ),
    );
  }
}
