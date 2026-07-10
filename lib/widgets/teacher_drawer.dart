import 'package:flutter/material.dart';
import 'package:flutter_application_2/Screens/auth/change_password.dart';
import 'package:flutter_application_2/Screens/auth/logout_screen.dart';
import 'package:flutter_application_2/Screens/teacher/view_timetable.dart';
import 'package:flutter_application_2/Screens/teacher/course_outline.dart';
import 'package:flutter_application_2/Screens/teacher/edit_dmc.dart';
import 'package:flutter_application_2/Screens/teacher/upload_result.dart';
import 'package:flutter_application_2/Screens/teacher/teacher_dashboard.dart';
import 'package:flutter_application_2/Screens/teacher/view_subjects.dart';
import 'package:flutter_application_2/Screens/teacher/students_list.dart';
import 'package:flutter_application_2/Screens/teacher/mark_attendance.dart';
import '../constants/app_colors.dart';

class TeacherDrawer extends StatelessWidget {
  const TeacherDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppColors.primaryBlue, // ✅ Same as AdminDrawer
        child: Column(
          children: [
            // ── Header — same layout as AdminDrawer ──
            const SizedBox(height: 50),
            const CircleAvatar(
              radius         : 40,
              backgroundColor: Colors.white,
              child          : Icon(Icons.person, size: 50,
                  color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 10),
            const Text(
              "Teacher Panel",
              style: TextStyle(
                  color     : Colors.white,
                  fontSize  : 18,
                  fontWeight: FontWeight.bold),
            ),
            const Divider(
                color: Colors.white54, indent: 20, endIndent: 20, height: 40),

            // ── Navigation — same flat tile style as AdminDrawer ──
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Dashboard
                  _buildNavTile(
                    context,
                    Icons.dashboard,
                    "Dashboard",
                    const TeacherDashboard(),
                    isReplacement: true,
                  ),

                  // Academic
                  _buildNavTile(context, Icons.menu_book,
                      "View Subjects",
                      const ViewSubjectsScreen(fromDrawer: true)),
                  _buildNavTile(context, Icons.people,
                      "Students List",
                      const StudentsListScreen(fromDrawer: true)),
                  _buildNavTile(context, Icons.how_to_reg,
                      "Mark Attendance",
                      const MarkAttendanceScreen(fromDrawer: true)),
                  _buildNavTile(context, Icons.calendar_month,
                      "View Timetable",
                      const TeacherWeeklyTimetable()),

                  const Divider(
                      color: Colors.white24, indent: 20, endIndent: 20),

                  // Tools
                  _buildNavTile(context, Icons.edit_note,
                      "Edit DMC", EditDMCScreen()),
                  _buildNavTile(context, Icons.upload_file,
                      "Upload Result", UploadResultScreen()),
                  _buildNavTile(context, Icons.book,
                      "Course Outline", CourseOutlineScreen()),
                  _buildNavTile(context, Icons.lock_reset,
                      "Change Password", ChangePasswordScreen()),

                  const Divider(color: Colors.white24),

                  // Logout
                  _buildNavTile(
                    context,
                    Icons.logout,
                    "Logout",
                    LogoutScreen(previousScreen: const TeacherDashboard()),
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

  // ✅ Exact same helper as AdminDrawer
  Widget _buildNavTile(
    BuildContext context,
    IconData     icon,
    String       title,
    Widget?      destination, {
    bool isReplacement = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        title,
        style: const TextStyle(
            color     : Colors.white,
            fontSize  : 14,
            fontWeight: FontWeight.w400),
      ),
      onTap: () {
        Navigator.pop(context); // close drawer
        if (destination != null) {
          if (isReplacement) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => destination),
              (route) => false,
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => destination),
            );
          }
        }
      },
      hoverColor   : Colors.white10,
      visualDensity: VisualDensity.compact,
    );
  }
}