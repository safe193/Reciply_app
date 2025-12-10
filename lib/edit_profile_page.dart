import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required String currentName, required String currentPhotoUrl});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  File? _pickedImage;
  final TextEditingController _nameController =
      TextEditingController(text: FirebaseAuth.instance.currentUser?.displayName ?? '');
  bool _isSaving = false;

  Future pickImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _pickedImage = File(picked.path);
    });
  }

  Future saveProfile() async {
    setState(() => _isSaving = true);
    final user = FirebaseAuth.instance.currentUser;
    String? photoUrl;

    if (_pickedImage != null) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('profilePics/${user!.uid}_${DateTime.now().millisecondsSinceEpoch}');
      await ref.putFile(_pickedImage!);
      photoUrl = await ref.getDownloadURL();
    }

    await user?.updateDisplayName(_nameController.text);
    if (photoUrl != null) await user?.updatePhotoURL(photoUrl);

    final prefs = await SharedPreferences.getInstance();
    if (photoUrl != null) prefs.setString('profilePicUrl', photoUrl);
    prefs.setString('username', _nameController.text);

    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile updated successfully')));
    Navigator.pop(context);
  }

  Future deleteProfilePic() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profilePicUrl');
    final user = FirebaseAuth.instance.currentUser;
    await user?.updatePhotoURL(null);
    setState(() {
      _pickedImage = null;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile picture deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: const Color(0xFFFE6D73),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: _pickedImage != null
                    ? FileImage(_pickedImage!)
                    : (user?.photoURL != null
                        ? NetworkImage(user!.photoURL!) as ImageProvider
                        : null),
                child: (_pickedImage == null && user?.photoURL == null)
                    ? const Icon(Icons.camera_alt, size: 40, color: Colors.black54)
                    : null,
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: _isSaving ? null : saveProfile,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : const Text('Save'),
                ),
                if (user?.photoURL != null || _pickedImage != null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE6D73)),
                    onPressed: deleteProfilePic,
                    child: const Text('Delete Photo'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
