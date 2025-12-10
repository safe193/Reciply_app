import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String username = "User";
  String email = "user@example.com";
  String photoUrl = "";
  bool isLoading = true;

  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    if (currentUserId.isEmpty) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(currentUserId)
          .get();

      if (doc.exists) {
        setState(() {
          username = doc["username"] ?? FirebaseAuth.instance.currentUser?.displayName ?? "User";
          email = doc["email"] ?? FirebaseAuth.instance.currentUser?.email ?? "user@example.com";
          photoUrl = doc["profilePic"] ?? FirebaseAuth.instance.currentUser?.photoURL ?? "";
          isLoading = false;
        });
      } else {
        setState(() {
          username = FirebaseAuth.instance.currentUser?.displayName ?? "User";
          email = FirebaseAuth.instance.currentUser?.email ?? "user@example.com";
          photoUrl = FirebaseAuth.instance.currentUser?.photoURL ?? "";
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading user info: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.grey.shade100,
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFE6D73), Color(0xFFFEC2B1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : Align(
                    alignment: Alignment.bottomLeft,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                          child: photoUrl.isEmpty
                              ? const Icon(Icons.person, size: 30, color: Color(0xFFFE6D73))
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Welcome, $username",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildDrawerItem(Icons.home_outlined, "Home", context, onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/home');
                }),
                _buildDrawerItem(Icons.settings, "Settings", context, onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settingsPage');
                }),
                _buildDrawerItem(Icons.info_outline, "About", context, onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/aboutPage');
                }),
                _buildDrawerItem(Icons.logout, "Log Out", context, onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/logOut');
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, BuildContext context, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Material(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
        child: ListTile(
          onTap: onTap ?? () {},
          leading: Icon(icon, color: const Color(0xFFFE6D73)),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
