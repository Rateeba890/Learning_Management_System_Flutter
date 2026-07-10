import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_2/providers/auth_provider.dart';
import 'package:flutter_application_2/constants/app_colors.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  String selectedRole = 'student';

  bool obscurePass = true;
  bool obscureConfirm = true;

  String? error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    setState(() => error = null);

    if (name.isEmpty || email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      setState(() => error = "All fields are required");
      return;
    }

    if (pass != confirm) {
      setState(() => error = "Passwords do not match");
      return;
    }

    if (pass.length < 6) {
      setState(() => error = "Password must be at least 6 characters");
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);

    //  ONLY 4 PARAMETERS (FIXED)
    final result = await auth.signUp(
      name,
      email,
      pass,
      selectedRole,
    );

    if (!mounted) return;

    if (result != null) {
      setState(() => error = result);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account Created Successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign Up", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: AppColors.primaryBlue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: ClipOval(
                child: Image.asset(
                  "assets/images/p-removebg-preview.png",
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 30),

            _field(_nameController, "Name", Icons.person),
            const SizedBox(height: 12),

            _field(_emailController, "Email", Icons.email),
            const SizedBox(height: 12),

            _field(_passwordController, "Password", Icons.lock,
                isPass: true),
            const SizedBox(height: 12),

            _field(_confirmController, "Confirm Password", Icons.lock,
                isPass: true, isConfirm: true),

            const SizedBox(height: 12),

            _roleDropdown(),

            const SizedBox(height: 10),

            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: auth.isLoading ? null : _signup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: auth.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SIGN UP",
                        style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIELD
  Widget _field(TextEditingController c, String hint, IconData icon,
      {bool isPass = false, bool isConfirm = false}) {
    return TextField(
      controller: c,
      obscureText:
          isPass ? (isConfirm ? obscureConfirm : obscurePass) : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue),
        suffixIcon: isPass
            ? IconButton(
                icon: Icon(
                  (isConfirm ? obscureConfirm : obscurePass)
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    if (isConfirm) {
                      obscureConfirm = !obscureConfirm;
                    } else {
                      obscurePass = !obscurePass;
                    }
                  });
                },
              )
            : null,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ROLE
  Widget _roleDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedRole,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'student', child: Text("Student")),
        DropdownMenuItem(value: 'teacher', child: Text("Teacher"))
      ],
      onChanged: (v) => setState(() => selectedRole = v!),
    );
  }
}