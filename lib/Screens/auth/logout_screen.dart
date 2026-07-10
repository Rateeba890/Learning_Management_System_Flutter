import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/Screens/auth/sign_in.dart';
import 'package:flutter_application_2/constants/app_colors.dart';

class LogoutScreen extends StatelessWidget {

  final Widget previousScreen;

  const LogoutScreen({
    super.key,
    required this.previousScreen,
  });

  Future<void> _logout(BuildContext context) async {

    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF4F7FA),

      appBar: AppBar(

        title: const Text(
          "Logout",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        backgroundColor: AppColors.primaryBlue,

        foregroundColor: Colors.white,

        elevation: 0,
      ),

      body: Center(

        child: SingleChildScrollView(

          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),

          child: Container(

            width: double.infinity,

            padding: const EdgeInsets.all(28),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius: BorderRadius.circular(28),

              boxShadow: [

                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Column(

              mainAxisSize: MainAxisSize.min,

              children: [

                // ===== ICON =====

                Container(

                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(

                    shape: BoxShape.circle,

                    gradient: LinearGradient(
                      colors: [
                        Colors.red.shade300,
                        Colors.red.shade500,
                      ],
                    ),
                  ),

                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),

                const SizedBox(height: 28),

                // ===== TITLE =====

                const Text(

                  "Leaving So Soon?",

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 12),

                // ===== SUBTITLE =====

                Text(

                  "Are you sure you want to logout from your student portal account?",

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 35),

                // ===== LOGOUT BUTTON =====

                SizedBox(

                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(

                    onPressed: () => _logout(context),

                    icon: const Icon(Icons.logout),

                    label: const Text(

                      "YES, LOGOUT",

                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontSize: 15,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(

                      backgroundColor: Colors.red.shade500,

                      foregroundColor: Colors.white,

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ===== CANCEL BUTTON =====

                SizedBox(

                  width: double.infinity,
                  height: 55,

                  child: OutlinedButton.icon(

                    onPressed: () {

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => previousScreen,
                        ),
                      );
                    },

                    icon: const Icon(Icons.arrow_back_ios_new_rounded),

                    label: const Text(

                      "NO, STAY CONNECTED",

                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    style: OutlinedButton.styleFrom(

                      foregroundColor: AppColors.primaryBlue,

                      side: BorderSide(
                        color: Colors.blue.shade200,
                        width: 1.5,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // ===== FOOTER TEXT =====

                Text(

                  "Your session will end securely.",

                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}