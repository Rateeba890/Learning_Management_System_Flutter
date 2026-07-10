import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/services/ad_service.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';
import 'package:flutter_application_2/widgets/student_drawer.dart';

class TimeTableScreen extends StatefulWidget {
  const TimeTableScreen({super.key});

  @override
  State<TimeTableScreen> createState() => _TimeTableScreenState();
}

class _TimeTableScreenState extends State<TimeTableScreen> {
  String selectedDay = 'Mon';

  @override
  void initState() {
    super.initState();
    AdService.loadBanner(
      screen: AdScreen.studentDashboard,
      onLoaded: () { if (mounted) setState(() {}); },
    );
  }

  @override
  void dispose() {
    AdService.disposeBanner(AdScreen.studentDashboard);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Please login again.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Student Timetable",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF1E88E5)]),
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const StudentDrawer(),
      // ✅ Simple BottomNav — no Column wrapping with ad (that caused double ad)
      bottomNavigationBar: const BottomNav(
        currentIndex: 0,
        role: BottomNavRole.student,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() as Map<String, dynamic>?;
          final timetable = (data?['timetable'] as Map<String, dynamic>?) ?? {
            'Mon': [
              {'time': '09:00 AM', 'subject': 'HCI', 'room': 'CR-01'},
              {'time': '10:30 AM', 'subject': 'OOP', 'room': 'Lab-02'},
              {'time': '11:30 AM', 'subject': 'DB', 'room': 'Lab-03'},
            ],
          };

          final daySchedule = List<Map<String, dynamic>>.from(timetable[selectedDay] ?? []);

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _header(),
                      const SizedBox(height: 16),
                      _daySelector(),
                      const SizedBox(height: 16),
                      if (daySchedule.isEmpty)
                        _emptyState()
                      else
                        ...daySchedule.map((item) => _classCard(
                          item['time']?.toString() ?? 'TBD',
                          item['subject']?.toString() ?? 'Subject',
                          item['room']?.toString() ?? 'Room',
                        )),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // ✅ Ad appears once here only
              if (AdService.isLoadedFor(AdScreen.studentDashboard) &&
                  AdService.bannerAdFor(AdScreen.studentDashboard) != null)
                SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: AdService.bannerAdFor(AdScreen.studentDashboard)!.size.height.toDouble(),
                    child: AdWidget(ad: AdService.bannerAdFor(AdScreen.studentDashboard)!),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: const Color(0xFF1976D2).withValues(alpha: 0.35),
              blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -20, top: -20,
            child: Container(width: 90, height: 90,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08)))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Student Timetable",
                  style: TextStyle(color: Colors.white, fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text("Your weekly academic schedule",
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_month, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text("Weekly Schedule",
                        style: TextStyle(color: Colors.white, fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _daySelector() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: days.map((day) {
          final isSelected = day == selectedDay;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedDay = day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1976D2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(day,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? Colors.white : Colors.grey,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _classCard(String time, String subject, String room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border(left: BorderSide(color: Color(0xFF1976D2), width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF1976D2).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.access_time_filled_rounded,
                  color: Color(0xFF1976D2), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$time — $subject",
                      style: const TextStyle(fontWeight: FontWeight.bold,
                          fontSize: 15, color: Color(0xFF1A237E))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.room_rounded, size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text("Room: $room",
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text("No classes on $selectedDay",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text("Enjoy your free day!",
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}