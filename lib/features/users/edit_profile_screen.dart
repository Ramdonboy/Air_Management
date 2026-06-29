import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  File? _image;
  String? imageUrl;

  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future loadUserData() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data()!;

    nameController.text = data['name'];
    phoneController.text = data['phone'];
    imageUrl = data['image'];
    setState(() {});
  }

  /// 📷 PICK IMAGE
  Future pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      _image = File(picked.path);
      setState(() {});
    }
  }

  /// ☁️ UPLOAD IMAGE
  Future<String?> uploadImage() async {
    if (_image == null) return imageUrl;

    final ref = FirebaseStorage.instance.ref().child("profile/$uid.jpg");
    await ref.putFile(_image!);
    return await ref.getDownloadURL();
  }

  /// 💾 SAVE DATA
  Future saveProfile() async {
    final url = await uploadImage();

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'name': nameController.text,
      'phone': phoneController.text,
      'image': url,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// IMAGE
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _image != null
                    ? FileImage(_image!)
                    : (imageUrl != null
                        ? NetworkImage(imageUrl!) as ImageProvider
                        : null),
                child: _image == null && imageUrl == null
                    ? Icon(Icons.camera_alt, size: 30)
                    : null,
              ),
            ),

            SizedBox(height: 20),

            /// NAME
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Name"),
            ),

            SizedBox(height: 10),

            /// PHONE
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: "Phone"),
            ),

            SizedBox(height: 30),

            /// SAVE BUTTON
            ElevatedButton(
              onPressed: saveProfile,
              child: Text("Save"),
            )
          ],
        ),
      ),
    );
  }
}