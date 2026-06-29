import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String email = "";
  String imageUrl = "";

  bool isEditing = false;
  bool isLoading = false;

  Uint8List? selectedImage;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists) return;

      final data = doc.data()!;

      setState(() {
        nameController.text = data['name'] ?? '';
        phoneController.text = data['phone'] ?? '';
        email = data['email'] ?? '';
        imageUrl = data['image'] ?? '';
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();

      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      setState(() {
        selectedImage = bytes;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<String?> uploadImage() async {
    try {
      if (selectedImage == null) return imageUrl;

      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$uid.jpg');

      await ref.putData(selectedImage!);

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint(e.toString());
      return imageUrl;
    }
  }

  Future<void> saveProfile() async {
    try {
      setState(() {
        isLoading = true;
      });

      final photoUrl = await uploadImage();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        "name": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "image": photoUrl,
      });

      setState(() {
        imageUrl = photoUrl ?? "";
        isEditing = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile Updated Successfully"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white24,
        ),
      ),
      child: child,
    );
  }

  InputDecoration fieldDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.blue),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? profileImage;

    if (selectedImage != null) {
      profileImage = MemoryImage(selectedImage!);
    } else if (imageUrl.isNotEmpty) {
      profileImage = NetworkImage(imageUrl);
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          "My Profile",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),

                const SizedBox(height: 25),

                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 75,
                      backgroundColor: Colors.white24,
                      backgroundImage: profileImage,
                      child: profileImage == null
                          ? const Icon(
                              Icons.person,
                              size: 80,
                              color: Colors.white,
                            )
                          : null,
                    ),

                    InkWell(
                      onTap: pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  nameController.text.isEmpty
                      ? "User"
                      : nameController.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Premium Member ✈️",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 30),

                glassCard(
                  child: Column(
                    children: [
                      TextField(
                        controller: nameController,
                        enabled: isEditing,
                        onChanged: (_) {
                          setState(() {});
                        },
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                        decoration: fieldDecoration(
                          "Name",
                          Icons.person,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        enabled: false,
                        controller:
                            TextEditingController(text: email),
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                        decoration: fieldDecoration(
                          "Email",
                          Icons.email,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: phoneController,
                        enabled: isEditing,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                        decoration: fieldDecoration(
                          "Phone Number",
                          Icons.phone,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                if (!isEditing)
                  Center(
                    child: SizedBox(
                      width: 220,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Edit Profile"),
                        onPressed: () {
                          setState(() {
                            isEditing = true;
                          });
                        },
                      ),
                    ),
                  ),

                if (isEditing)
                  Center(
                    child: SizedBox(
                      width: 220,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: Text(
                          isLoading
                              ? "Saving..."
                              : "Save Changes",
                        ),
                        onPressed:
                            isLoading ? null : saveProfile,
                      ),
                    ),
                  ),

                const SizedBox(height: 15),

                Center(
                  child: SizedBox(
                    width: 220,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text("Logout"),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();

                        if (!mounted) return;

                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}