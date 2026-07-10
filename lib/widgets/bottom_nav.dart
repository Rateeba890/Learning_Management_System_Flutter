import 'package:flutter/material.dart';
import 'package:flutter_application_2/Screens/teacher/teacher_dashboard.dart';
import 'package:flutter_application_2/Screens/student/student_dashboard.dart';
import 'package:flutter_application_2/Screens/student/view_profile.dart';
import 'package:flutter_application_2/Screens/notifications/notifications_screen.dart';
import 'package:flutter_application_2/Screens/admin/admin_dashboard.dart';

enum BottomNavRole { student, teacher, admin }

class BottomNav extends StatefulWidget {
  final int currentIndex;
  final BottomNavRole role;

  const BottomNav({
    super.key,
    this.currentIndex = 0,
    this.role = BottomNavRole.student,
  });

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.currentIndex;
  }

  void _onTap(int index) {
    if (index == selectedIndex) return;
    setState(() => selectedIndex = index);
    switch (widget.role) {
      case BottomNavRole.student:
        _navigateStudent(index);
        break;
      case BottomNavRole.teacher:
        _navigateTeacher(index);
        break;
      case BottomNavRole.admin:
        _navigateAdmin(index);
        break;
    }
  }

  void _navigateStudent(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const StudentDashboardScreen()));
        break;
      case 1:
        Navigator.pushReplacement(context,
            MaterialPageRoute(
                builder: (_) => const NotificationsScreen(
                    role: BottomNavRole.student)));
        break;
      case 2:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const StudentProfileScreen()));
        break;
    }
  }

  void _navigateTeacher(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const TeacherDashboard()));
        break;
      case 1:
        Navigator.pushReplacement(context,
            MaterialPageRoute(
                builder: (_) => const NotificationsScreen(
                    role: BottomNavRole.teacher)));
        break;
      case 2:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const TeacherDashboard()));
        break;
    }
  }

  void _navigateAdmin(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const AdminDashboard()));
        break;
      case 1:
        Navigator.pushReplacement(context,
            MaterialPageRoute(
                builder: (_) => const NotificationsScreen(
                    role: BottomNavRole.admin)));
        break;
      case 2:
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const AdminDashboard()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: _onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF1976D2),
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications),
          label: 'Notifications',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}