import 'package:flutter/material.dart';
import 'package:flutter_application_2/Screens/auth/logout_screen.dart';
import 'package:flutter_application_2/constants/app_colors.dart';

import 'package:flutter_application_2/Screens/admin/admin_dashboard.dart';
import 'package:flutter_application_2/Screens/admin/edit_student_profile.dart';
import 'package:flutter_application_2/Screens/admin/view_dmc.dart';
import 'package:flutter_application_2/Screens/admin/block_account.dart';
import 'package:flutter_application_2/Screens/admin/add_student_screen.dart';
import 'package:flutter_application_2/Screens/admin/remove_student_screen.dart';
import 'package:flutter_application_2/Screens/admin/add_teacher.dart';
import 'package:flutter_application_2/Screens/admin/remove_teacher.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppColors.primaryBlue,
        child: Column(
          children: [
            const SizedBox(height: 50),
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 50, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 10),
            const Text(
              "Admin Panel",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const Divider(
                color: Colors.white54, indent: 20, endIndent: 20, height: 40),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildNavTile(
                    context,
                    Icons.dashboard,
                    "Dashboard",
                    const AdminDashboard(),
                    isReplacement: true,
                  ),
                  _buildNavTile(
                    context,
                    Icons.edit_note,
                    "Edit Student Profile",
                    const EditStudentProfile(),
                  ),
                  _buildNavTile(
                    context,
                    Icons.description,
                    "View DMC",
                    const ViewDMCScreen(openedFromDrawer: true),   // ✅
                  ),
                  _buildNavTile(
                    context,
                    Icons.lock_outline,
                    "Block Account",
                    const BlockAccountsScreen(openedFromDrawer: true), // ✅
                  ),
                  const Divider(
                      color: Colors.white24, indent: 20, endIndent: 20),
                  _buildNavTile(
                    context,
                    Icons.person_add,
                    "Add Student",
                    const AddStudentScreen(openedFromDrawer: true),  // ✅
                  ),
                  _buildNavTile(
                    context,
                    Icons.person_remove,
                    "Remove Student",
                    const RemoveStudentScreen(),
                  ),
                  _buildNavTile(
                    context,
                    Icons.group_add,
                    "Add Teacher",
                    const AddTeacherScreen(openedFromDrawer: true),  // ✅
                  ),
                  _buildNavTile(
                    context,
                    Icons.group_remove,
                    "Remove Teacher",
                    const RemoveTeacherScreen(),
                  ),
                  const Divider(color: Colors.white24),
                  _buildNavTile(
                    context,
                    Icons.logout,
                    "Logout",
                    LogoutScreen(previousScreen: const AdminDashboard()),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTile(
    BuildContext context,
    IconData icon,
    String title,
    Widget? destination, {
    bool isReplacement = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        title,
        style: const TextStyle(
            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w400),
      ),
      onTap: () {
        Navigator.pop(context);
        if (destination != null) {
          if (isReplacement) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => destination),
              (route) => false,
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => destination),
            );
          }
        }
      },
      hoverColor: Colors.white10,
      visualDensity: VisualDensity.compact,
    );
  }
}