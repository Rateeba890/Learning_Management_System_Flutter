import 'package:flutter/material.dart';
import 'package:flutter_application_2/Screens/admin/view_dmc.dart';
import 'package:flutter_application_2/Screens/auth/change_password.dart';
import 'package:flutter_application_2/Screens/auth/logout_screen.dart';
import 'package:flutter_application_2/Screens/notifications/notifications_screen.dart';
import 'package:flutter_application_2/Screens/student/current_courses.dart';
import 'package:flutter_application_2/Screens/student/dues_summary.dart';
import 'package:flutter_application_2/Screens/student/feedback.dart';
import 'package:flutter_application_2/Screens/student/register_courses.dart';
import 'package:flutter_application_2/Screens/student/student_dashboard.dart';
import 'package:flutter_application_2/Screens/student/student_dmc.dart';
import 'package:flutter_application_2/Screens/student/timetable.dart';
import 'package:flutter_application_2/Screens/student/view_profile.dart';
import 'package:flutter_application_2/constants/app_colors.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppColors.primaryBlue,
        child: Column(
          children: [
            // ── Header ──
            const SizedBox(height: 50),
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 50, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 10),
            const Text(
              "Student Panel",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(
              color: Colors.white54,
              indent: 20,
              endIndent: 20,
              height: 40,
            ),

            // ── Navigation Menu ──
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 1. Dashboard
                  _buildNavTile(
                    context,
                    Icons.dashboard,
                    "Dashboard",
                    const StudentDashboardScreen(),
                    isReplacement: true,
                  ),

                  // 2. Student Features
                  _buildNavTile(context, Icons.person_outline, "View Profile",
                      const StudentProfileScreen()),
                  _buildNavTile(context, Icons.app_registration,
                      "Register Course", const RegisterCourseScreen()),
                  _buildNavTile(context, Icons.book_outlined, "Current Courses",
                      CurrentCoursesScreen()),
                  _buildNavTile(context, Icons.calendar_month, "TimeTable",
                      const TimeTableScreen()),
                  _buildNavTile(context, Icons.assignment_outlined, "DMC",
                      const StudentDmcScreen()),

                  // ── Notifications (shows system logs) ──
                  _buildNavTile(
                    context,
                    Icons.notifications_outlined,
                    "Notifications",
                    const NotificationsScreen(),
                  ),

                  const Divider(
                      color: Colors.white24, indent: 20, endIndent: 20),

                  // 3. Settings & Finance
                  _buildNavTile(context, Icons.lock_reset, "Change Password",
                      const ChangePasswordScreen()),
                  _buildNavTile(context, Icons.account_balance_wallet,
                      "Dues Summary", const DuesSummaryScreen()),
                  _buildNavTile(context, Icons.feedback_outlined, "Feedback",
                      const FeedbackScreen()),

                  const Divider(color: Colors.white24),

                  // 4. Logout
                  _buildNavTile(
                    context,
                    Icons.logout,
                    "Logout",
                    LogoutScreen(previousScreen: const StudentDashboardScreen()),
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
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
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