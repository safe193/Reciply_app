import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String appVersion = "Loading...";

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = info.version;
    });
  }

  Future<void> _sendEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: "safanassar2004@example.com",
      query: "subject=App Support",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _callPhone() async {
    final uri = Uri(scheme: 'tel', path: "+21624390343");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Widget _buildCard({required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About"),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey.shade200,
                child: const Text(
                  "R",
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "My Awesome App",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            Text(
              "Version $appVersion",
              style: TextStyle(color: Colors.grey.shade600),
            ),

            const SizedBox(height: 30),

            _buildCard(
              child: const Text(
                "This application is designed to provide a smooth and modern user "
                "experience while helping you manage your tasks easily. "
                "We are constantly working on improving the app.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),

            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: const [
                  Icon(Icons.contact_mail, size: 20),
                  SizedBox(width: 10),
                  Text(
                    "Contact Us",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  )
                ],
              ),
            ),

            const SizedBox(height: 10),

            _buildCard(
              child: ListTile(
                leading: const Icon(Icons.email, color: Colors.redAccent),
                title: const Text("safanassar2004@example.com"),
                onTap: _sendEmail,
              ),
            ),

            _buildCard(
              child: ListTile(
                leading: const Icon(Icons.phone, color: Colors.redAccent),
                title: const Text("+216-24-390-343"),
                onTap: _callPhone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
