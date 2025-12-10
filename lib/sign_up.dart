import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;

  String? userNameError;
  String? emailError;
  String? passwordError;

  @override
  void dispose() {
    userNameController.dispose();
    passwordController.dispose();
    emailController.dispose();
    super.dispose();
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

      if (!mounted) return userCredential.user;
      Navigator.pushReplacementNamed(context, '/home');

      return userCredential.user;
    } catch (e) {
      debugPrint("Email SignUp Error: $e");
      return null;
    }
  }

  bool validateInputs() {
    bool isValid = true;

    setState(() {
      if (userNameController.text.trim().isEmpty) {
        userNameError = 'Please enter your name';
        isValid = false;
      } else {
        userNameError = null;
      }

      if (emailController.text.trim().isEmpty || !emailController.text.contains('@')) {
        emailError = 'Please enter a valid email';
        isValid = false;
      } else {
        emailError = null;
      }

      if (passwordController.text.trim().isEmpty || passwordController.text.trim().length < 6) {
        passwordError = 'Password must be at least 6 characters';
        isValid = false;
      } else {
        passwordError = null;
      }
    });

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: size.height,
            width: size.width,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFE6D73), Color(0xFFFEC2B1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          Positioned(
            top: -size.width * 0.25,
            right: -size.width * 0.25,
            child: Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha((0.1 * 255).toInt()),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -size.width * 0.35,
            left: -size.width * 0.3,
            child: Container(
              width: size.width * 0.7,
              height: size.width * 0.7,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha((0.1 * 255).toInt()),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.chevron_left, color: Colors.white, size: 32),
                    onPressed: () => Navigator.pop(context),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
                    child: Text(
                      "Sign Up",
                      style: TextStyle(
                        fontSize: size.width * 0.12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: const [
                          Shadow(
                            blurRadius: 5,
                            color: Colors.black26,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
                    child: Column(
                      children: [
                        _buildTextField(
                          userNameController,
                          "User Name",
                          Icons.person,
                          errorText: userNameError,
                        ),
                        const SizedBox(height: 15),
                        _buildTextField(
                          emailController,
                          "Email",
                          Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          errorText: emailError,
                        ),
                        const SizedBox(height: 15),
                        _buildTextField(
                          passwordController,
                          "Password",
                          Icons.lock_outline,
                          obscureText: _isObscure,
                          toggleObscure: () {
                            setState(() => _isObscure = !_isObscure);
                          },
                          errorText: passwordError,
                        ),
                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    if (!validateInputs()) return;

                                    setState(() => _isLoading = true);

                                    User? user = await signUpWithEmail(
                                      userNameController.text.trim(),
                                      emailController.text.trim(),
                                      passwordController.text.trim(),
                                    );

                                    setState(() => _isLoading = false);

                                    if (!mounted) return;

                                    if (user != null) {
                                      Navigator.pushReplacementNamed(context, '/home');
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                              elevation: 4,
                              backgroundColor: Colors.white,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Color(0xFFFE6D73))
                                : Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontSize: size.width * 0.045,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFFE6D73),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account? ", style: TextStyle(color: Colors.white70)),
                            TextButton(
                              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                              child: const Text(
                                "Login",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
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

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? toggleObscure,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            suffixIcon: toggleObscure != null
                ? IconButton(
                    icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility),
                    onPressed: toggleObscure,
                  )
                : null,
            filled: true,
            fillColor: Colors.white.withAlpha((0.9 * 255).toInt()),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (errorText != null)
  Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 4),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.red.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      errorText,
      style: TextStyle(
        color: Colors.red.shade900,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

      ],
    );
  }
}
