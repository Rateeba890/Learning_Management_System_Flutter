import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_2/constants/app_colors.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {

  final TextEditingController _emailController =
      TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      _emailController.text = user.email ?? "";
    }
  }

  // ================= RESET PASSWORD =================

  Future<void> _resetPassword() async {

    final email = _emailController.text.trim();

    if (email.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter email"),
        ),
      );

      return;
    }

    setState(() => _loading = true);

    try {

      // 🔥 SEND RESET EMAIL

      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password reset email sent successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );

    } on FirebaseAuthException catch (e) {

      String msg = "Something went wrong";

      if (e.code == 'user-not-found') {
        msg = "No user found with this email";
      }

      else if (e.code == 'invalid-email') {
        msg = "Invalid email";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => _loading = false);
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Forgot Password"),

        centerTitle: true,

        backgroundColor: AppColors.primaryBlue,

        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            _header(),

            const SizedBox(height: 30),

            // ===== EMAIL FIELD =====

            TextField(

              controller: _emailController,

              decoration: InputDecoration(

                hintText: "Enter your email",

                prefixIcon: const Icon(
                  Icons.email,
                  color: Colors.blue,
                ),

                filled: true,

                fillColor: Colors.grey[100],

                border: OutlineInputBorder(

                  borderRadius:
                      BorderRadius.circular(12),

                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ===== BUTTON =====

            SizedBox(

              width: double.infinity,

              height: 50,

              child: ElevatedButton(

                onPressed:
                    _loading ? null : _resetPassword,

                style: ElevatedButton.styleFrom(

                  backgroundColor:
                      AppColors.primaryBlue,

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),

                child: _loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(

                        "SEND RESET EMAIL",

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _header() {

    return Container(

      width: double.infinity,

      height: 140,

      decoration: BoxDecoration(

        gradient: const LinearGradient(
          colors: [
            AppColors.primaryBlue,
            Color(0xFF1E88E5),
          ],
        ),

        borderRadius: BorderRadius.circular(25),
      ),

      child: const Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(
            Icons.lock_reset,
            size: 55,
            color: Colors.white,
          ),

          SizedBox(height: 10),

          Text(

            "Forgot Password?",

            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 5),

          Text(

            "We will send a reset link to your email",

            style: TextStyle(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}