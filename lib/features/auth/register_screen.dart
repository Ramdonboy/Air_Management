import 'dart:ui'; // ✅ REQUIRED for BackdropFilter
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isLoading = false;
  bool isDark = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        /// ✈️ BACKGROUND IMAGE
        SizedBox.expand(
          child: Image.asset(
            "assets/images/register_banner.jpg",
            fit: BoxFit.cover,
          ),
        ),

        /// 🌑 DARK OVERLAY
        Container(
          color: Colors.black.withOpacity(0.5),
        ),

        /// ✨ FORM
        Center(
          child: SingleChildScrollView(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white.withOpacity(0.1), // ✅ FIXED
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2), // ✅ FIXED
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_add,
                          size: 50, color: Colors.white),

                      const SizedBox(height: 10),

                      const Text(
                        "Create Account",
                        style: TextStyle(
                            fontSize: 22, color: Colors.white),
                      ),

                      const SizedBox(height: 25),

                      /// 👤 NAME
                      TextField(
                        controller: nameController,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration:
                            inputStyle("Full Name", Icons.person),
                      ),

                      const SizedBox(height: 12),

                      /// 📱 PHONE
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration: inputStyle(
                            "Phone Number", Icons.phone),
                      ),

                      const SizedBox(height: 12),

                      /// 📧 EMAIL
                      TextField(
                        controller: emailController,
                        keyboardType:
                            TextInputType.emailAddress,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration:
                            inputStyle("Email", Icons.email),
                      ),

                      const SizedBox(height: 12),

                      /// 🔐 PASSWORD
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration: inputStyle(
                                "Password", Icons.lock)
                            .copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white70,
                            ),
                            onPressed: () => setState(() =>
                                obscurePassword =
                                    !obscurePassword),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// 🔐 CONFIRM PASSWORD
                      TextField(
                        controller:
                            confirmPasswordController,
                        obscureText:
                            obscureConfirmPassword,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration: inputStyle(
                                "Confirm Password",
                                Icons.lock_outline)
                            .copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureConfirmPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white70,
                            ),
                            onPressed: () => setState(() =>
                                obscureConfirmPassword =
                                    !obscureConfirmPassword),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      /// 🚀 REGISTER BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                              isLoading ? null : register,
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.white,
                            foregroundColor:
                                Colors.black,
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      12),
                            ),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.black,
                                )
                              : const Text("Register"),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// 🔁 LOGIN NAVIGATION
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context),
                        child: const Text(
                          "Already have an account? Login",
                          style: TextStyle(
                              color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        /// 🔥 LOADER
        if (isLoading)
          Container(
            color: Colors.black.withOpacity(0.6),
            child: const Center(
              child: CircularProgressIndicator(
                  color: Colors.white),
            ),
          ),
      ],
    ),
  );
}

          /// 🔥 FULLSCREEN LOADER


/// 🎨 INPUT STYLE (FIXED)
InputDecoration inputStyle(String text, IconData icon) {
  return InputDecoration(
    hintText: text,
    hintStyle: const TextStyle(color: Colors.white70),
    prefixIcon: Icon(icon, color: Colors.white70),
    filled: true,
    fillColor: Colors.white.withOpacity(0.05), // ✅ FIXED (comma added)
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}

  /// ✅ REGISTER FUNCTION (FIXED)
  Future<void> register() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMsg("All fields are required");
      return;
    }

    if (!email.contains('@')) {
      showMsg("Enter valid email");
      return;
    }

    if (password != confirmPassword) {
      showMsg("Passwords do not match");
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = await _authService.register(
        email,
        password,
        name,
        phone,
      );

      if (!mounted) return;

      if (user != null) {
        /// ✅ STOP LOADING BEFORE UI ACTION
        setState(() => isLoading = false);

        /// ✅ SUCCESS MESSAGE
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Successful")),
        );

        await Future.delayed(const Duration(milliseconds: 600));

        /// ✅ NAVIGATION
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
        );
      } else {
        setState(() => isLoading = false);
        showMsg("Registration failed");
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      showMsg("Something went wrong");
      print(e); // debug
    }
  }
}
