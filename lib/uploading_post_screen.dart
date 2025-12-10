import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reciply/post_card.dart';

class UploadingPostScreen extends StatefulWidget {
  const UploadingPostScreen({super.key});

  @override
  State<UploadingPostScreen> createState() => _UploadingPostScreenState();
}

class _UploadingPostScreenState extends State<UploadingPostScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedFile;
  final TextEditingController _descriptionController = TextEditingController();

  bool _isUploading = false;
  double _progress = 0.0;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.photos,
      Permission.storage,
    ].request();

    statuses.forEach((perm, status) {
      debugPrint('Permission $perm: $status');
    });
  }

  // ------------------ Pick Image ------------------
  Future<void> _pickImage(ImageSource source) async {
    await _requestPermissions();

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );

      if (file != null) {
        debugPrint("Picked file path: ${file.path}");
        setState(() {
          _pickedFile = file;
        });
      } else {
        debugPrint("No file selected");
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      _showSnack("Failed to pick image.");
    }
  }

  Future<String?> _uploadFile(File file) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnack("You must be logged in.");
        return null;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storageRef = FirebaseStorage.instance
          .ref()
          .child("posts")
          .child(user.uid)
          .child("$timestamp.jpg");

      final uploadTask = storageRef.putFile(file);

      uploadTask.snapshotEvents.listen((event) {
        if (event.totalBytes > 0) {
          setState(() {
            _progress = event.bytesTransferred / event.totalBytes;
          });
        }
      });

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint("UPLOAD ERROR: $e");
      return null;
    }
  }

  Future<void> _createPostAndNavigate() async {
    if (_pickedFile == null) {
      _showSnack("Pick an image first.");
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnack("You must be logged in.");
      return;
    }

    setState(() {
      _isUploading = true;
      _progress = 0.0;
    });

    final file = File(_pickedFile!.path);
    final imageUrl = await _uploadFile(file);

    if (imageUrl == null) {
      setState(() => _isUploading = false);
      _showSnack("Upload failed.");
      return;
    }

    final postData = {
      "userId": user.uid,
      "username": user.displayName ?? "Unknown",
      "url": imageUrl,
      "type": "image",
      "description": _descriptionController.text.trim(),
      "createdAt": FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance.collection("posts").add(postData);

      setState(() => _isUploading = false);

      _showSnack("Uploaded successfully!");

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PostCard(
              user: postData["username"] as String,
              url: postData["url"] as String,
              type: postData["type"] as String,
              description: postData["description"] as String,
              postId: '',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("FIRESTORE ERROR: $e");
      setState(() => _isUploading = false);
      _showSnack("Failed to save post.");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(),
    );
  }
}
