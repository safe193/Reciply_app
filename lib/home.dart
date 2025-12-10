import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reciply/app_drawer.dart';
import 'package:reciply/post_card.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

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

  Future<void> pickMedia({required bool isImage}) async {
    await _requestPermissions(); 

    try {
      final picker = ImagePicker();
      final XFile? file = isImage
          ? await picker.pickImage(source: ImageSource.gallery)
          : await picker.pickVideo(source: ImageSource.gallery);

      if (file == null) return;

      File mediaFile = File(file.path);
      String fileName =
          "posts/${DateTime.now().millisecondsSinceEpoch}${isImage ? '.jpg' : '.mp4'}";
      final ref = FirebaseStorage.instance.ref().child(fileName);

      final uploadTask = ref.putFile(mediaFile);

      uploadTask.snapshotEvents.listen((event) {
        if (event.totalBytes > 0) {
          double progress = event.bytesTransferred / event.totalBytes;
          debugPrint(
              "${isImage ? 'Image' : 'Video'} upload progress: ${(progress * 100).toStringAsFixed(0)}%");
        }
      });

      final snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      String description = await _getDescription(context);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnack("You must be logged in.");
        return;
      }

      await FirebaseFirestore.instance.collection("posts").add({
        "url": downloadUrl,
        "type": isImage ? "image" : "video",
        "description": description.isNotEmpty
            ? description
            : (isImage ? "New image post" : "New video post"),
        "user": user.displayName ?? "Unknown",
        "timestamp": FieldValue.serverTimestamp(),
      });

      _showSnack("${isImage ? 'Image' : 'Video'} uploaded successfully!");
    } catch (e) {
      debugPrint("Media upload error: $e");
      _showSnack("Failed to upload ${isImage ? 'image' : 'video'}.");
    }
  }

  Future<String> _getDescription(BuildContext context) async {
    String desc = "";
    await showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text("Post Description"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Enter description..."),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                desc = controller.text;
                Navigator.pop(context);
              },
              child: const Text("Post"),
            ),
          ],
        );
      },
    );
    return desc;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      drawer: const AppDrawer(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: _buildAppBar(),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildPostsList()),
        ],
      ),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFE6D73), Color(0xFFFEC2B1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 8)],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Builder(
                    builder: (context) => GestureDetector(
                      onTap: () => Scaffold.of(context).openDrawer(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha((0.25 * 255).toInt()),
                        ),
                        child: const Icon(Icons.menu, size: 26, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Reciply",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                            color: Colors.white,
                            letterSpacing: 1.1),
                      ),
                      SizedBox(height: 3),
                      Text(
                        "Discover & Share Recipes",
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/profil'),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: Colors.white.withAlpha((0.25 * 255).toInt())),
                  child: const Icon(Icons.person_rounded, size: 28, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: const Offset(0, 3))],
        ),
        child: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: "Search posts...",
            border: InputBorder.none,
            icon: Icon(Icons.search, color: Colors.black54),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.toLowerCase();
            });
          },
        ),
      ),
    );
  }

  Widget _buildPostsList() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance.collection("posts").orderBy("timestamp", descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final posts = snapshot.data!.docs.where((post) {
          final user = post["user"].toString().toLowerCase();
          final desc = post["description"].toString().toLowerCase();
          return user.contains(_searchQuery) || desc.contains(_searchQuery);
        }).toList();

        if (posts.isEmpty)
          return const Center(child: Text("Nothing found.", style: TextStyle(color: Colors.black54, fontSize: 16)));

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return PostCard(
              postId: post.id,
              user: post["user"],
              url: post["url"],
              type: post["type"],
              description: post["description"],
              timestamp: post["timestamp"],
            );
          },
        );
      },
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          builder: (context) {
            return Container(
              padding: const EdgeInsets.all(20),
              height: 200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Upload Photo'),
                    onTap: () {
                      Navigator.pop(context);
                      pickMedia(isImage: true);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.videocam),
                    title: const Text('Upload Video'),
                    onTap: () {
                      Navigator.pop(context);
                      pickMedia(isImage: false);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
      backgroundColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFE6D73), Color(0xFFFEC2B1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 6)],
        ),
        child: const Icon(Icons.add, size: 35, color: Colors.white),
      ),
    );
  }
}
