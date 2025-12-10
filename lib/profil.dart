import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reciply/post_card.dart';
import 'edit_profile_page.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  String username = "User";
  String email = "user@example.com";
  String photoUrl = "";
  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(currentUserId)
        .get();

    if (doc.exists) {
      setState(() {
        username = doc.data()?["username"] ?? user?.displayName ?? "User";
        email = doc.data()?["email"] ?? user?.email ?? "user@example.com";
        photoUrl = doc.data()?["photoUrl"] ?? user?.photoURL ?? "";
      });
    } else {
      setState(() {
        username = user?.displayName ?? "User";
        email = user?.email ?? "user@example.com";
        photoUrl = user?.photoURL ?? "";
      });

      FirebaseFirestore.instance.collection("users").doc(currentUserId).set({
        "username": username,
        "email": email,
        "photoUrl": photoUrl,
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.black87),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfilePage(
                    currentName: username,
                    currentPhotoUrl: photoUrl,
                  ),
                ),
              );
              _loadUserInfo();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey.shade300,
            backgroundImage:
                photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
            child: photoUrl.isEmpty
                ? const Icon(Icons.person, size: 40, color: Colors.black54)
                : null,
          ),
          const SizedBox(height: 15),
          Text(
            username,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            email,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn("Posts"),
                _buildStatColumn("Liked"),
                _buildStatColumn("Saved"),
              ],
            ),
          ),
          const SizedBox(height: 15),

          Expanded(
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  TabBar(
                    indicatorColor: const Color(0xFFFE6D73),
                    labelColor: Colors.black87,
                    unselectedLabelColor: Colors.grey,
                    tabs: const [
                      Tab(text: "Posts"),
                      Tab(text: "Liked"),
                      Tab(text: "Saved"),
                    ],
                  ),

                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildPostsList(userPosts: true),
                        _buildPostsList(likedPosts: true),
                        _buildPostsList(savedPosts: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label) {
    Query query = FirebaseFirestore.instance.collection("posts");

    if (label == "Posts") {
      query = query.where("userId", isEqualTo: currentUserId);
    } else if (label == "Liked") {
      query = query.where("likedBy", arrayContains: currentUserId);
    } else if (label == "Saved") {
      query = query.where("savedBy", arrayContains: currentUserId);
    }

    return StreamBuilder(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        int count = snapshot.hasData
            ? (snapshot.data! as QuerySnapshot).docs.length
            : 0;

        return Column(
          children: [
            Text(count.toString(),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 5),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        );
      },
    );
  }

  Widget _buildPostsList({
    bool userPosts = false,
    bool likedPosts = false,
    bool savedPosts = false,
  }) {
    Query query = FirebaseFirestore.instance.collection("posts");

    if (userPosts) query = query.where("userId", isEqualTo: currentUserId);
    if (likedPosts) query = query.where("likedBy", arrayContains: currentUserId);
    if (savedPosts) query = query.where("savedBy", arrayContains: currentUserId);

    return StreamBuilder<QuerySnapshot>(
      stream: query.orderBy("createdAt", descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Center(
            child: Text("Nothing to show.",
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];

            return PostCard(
              postId: post.id,
              user: post["user"] ?? "Unknown",
              url: post["url"],
              type: post["type"],
              description: post["description"],
            );
          },
        );
      },
    );
  }
}
