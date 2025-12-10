import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import 'firebase_options.dart';
import 'home.dart';
import 'login.dart';
import 'sign_up.dart';
import 'profil.dart';
import 'uploading_post_screen.dart';
import 'settings_page.dart';
import 'logout.dart';
import 'about_page.dart';
import 'welcome.dart';

Future<User?> signInWithFacebook() async {
  try {
    final LoginResult result = await FacebookAuth.instance.login();

    if (result.status == LoginStatus.success && result.accessToken != null) {
      final OAuthCredential credential =
          FacebookAuthProvider.credential(result.accessToken!.tokenString);

      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      return userCredential.user;
    } else {
      debugPrint("Facebook Sign-In failed: ${result.status}");
      return null;
    }
  } catch (e) {
    debugPrint("Facebook Sign-In Error: $e");
    return null;
  }
}

Future<User?> signUpWithEmail(String userName, String email, String password) async {
  try {
    UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(userCredential.user!.uid)
        .set({
      'username': userName,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await userCredential.user?.updateDisplayName(userName);
    return userCredential.user;
  } catch (e) {
    debugPrint("Email SignUp Error: $e");
    return null;
  }
}

Future<User?> signInWithEmail(String email, String password) async {
  try {
    UserCredential userCredential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return userCredential.user;
  } catch (e) {
    debugPrint("Email Login Error: $e");
    return null;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
  Locale _locale = const Locale('en');

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeNotifier,
      builder: (context, ThemeMode mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: mode,
          locale: _locale,
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
          ],
          initialRoute: FirebaseAuth.instance.currentUser == null ? '/welcome' : '/home',
          routes: {
            '/welcome': (context) => const Welcome(),
            '/': (context) => const Home(),
            '/home': (context) => const Home(),
            '/login': (context) => Login(),
            '/signUp': (context) => SignUp(),
            '/profil': (context) => Profil(),
            '/uploadingPostScreen': (context) => UploadingPostScreen(),
            '/settingsPage': (context) => SettingsPage(
                  themeNotifier: themeNotifier,
                  onLocaleChange: _setLocale,
                ),
            '/logOut': (context) => LogoutPage(),
            '/aboutPage': (context) => AboutPage(),
            
          },
        );
      },
    );
  }
}
