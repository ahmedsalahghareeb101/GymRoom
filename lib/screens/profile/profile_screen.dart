
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController =
      TextEditingController();

  final ImagePicker _picker = ImagePicker();

  static const String _cloudName = 'athgynjw';
  static const String _uploadPreset = 'gymroom';

  XFile? _selectedImage;
  String? _photoUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _nameController.text = user?.displayName ?? '';
    _photoUrl = user?.photoURL;
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 900,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      _showMessage('Could not select image: $e');
    }
  }

  Future<String> _uploadImageToCloudinary(XFile image) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final bytes = await image.readAsBytes();

    final request = http.MultipartRequest('POST', uri);

    request.fields['upload_preset'] = _uploadPreset;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: image.name,
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        'Cloudinary upload failed (${response.statusCode}): '
        '${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    final uploadedUrl = data['secure_url'];

    if (uploadedUrl == null || uploadedUrl.toString().isEmpty) {
      throw Exception('Cloudinary did not return an image URL');
    }

    return uploadedUrl.toString();
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    final name = _nameController.text.trim();

    if (user == null) {
      _showMessage('Please login first');
      return;
    }

    if (name.isEmpty) {
      _showMessage('Please enter your name');
      return;
    }

    setState(() => _loading = true);

    try {
      String? photoUrl = _photoUrl;

      // Upload selected image to Cloudinary
      if (_selectedImage != null) {
        photoUrl = await _uploadImageToCloudinary(
          _selectedImage!,
        );
      }

      // Update Firebase Authentication
      await user.updateDisplayName(name);

      if (photoUrl != null && photoUrl.isNotEmpty) {
        await user.updatePhotoURL(photoUrl);
      }

      // Save profile in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': name,
        'photoUrl': photoUrl ?? '',
        'email': user.email ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await user.reload();

      if (!mounted) return;
      await context.read<AuthProvider>().loadUser(user.uid);

      if (!mounted) return;

      setState(() {
        _photoUrl = photoUrl;
        _selectedImage = null;
      });

      _showMessage('Profile saved successfully!');
    } catch (e) {
      debugPrint('PROFILE SAVE ERROR: $e');
      _showMessage('Failed to save profile: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildProfileImage() {
    if (_selectedImage != null) {
      return FutureBuilder(
        future: _selectedImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return CircleAvatar(
              radius: 65,
              backgroundImage: MemoryImage(snapshot.data!),
            );
          }

          return const CircleAvatar(
            radius: 65,
            child: CircularProgressIndicator(),
          );
        },
      );
    }

    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 65,
        backgroundImage: NetworkImage(_photoUrl!),
      );
    }

    return const CircleAvatar(
      radius: 65,
      child: Icon(Icons.person, size: 65),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildProfileImage(),

              const SizedBox(height: 15),

              TextButton.icon(
                onPressed: _loading ? null : _pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Choose Profile Picture'),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _nameController,
                enabled: !_loading,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Your Name',
                  hintText: 'Enter your name',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveProfile,
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Save Profile',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
