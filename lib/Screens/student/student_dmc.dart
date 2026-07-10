import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/services/ad_service.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';
import 'package:flutter_application_2/widgets/student_drawer.dart';

class StudentDmcScreen extends StatefulWidget {
  const StudentDmcScreen({super.key});

  @override
  State<StudentDmcScreen> createState() => _StudentDmcScreenState();
}

class _StudentDmcScreenState extends State<StudentDmcScreen> {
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
      return const Scaffold(body: Center(child: Text("Login required")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("View Subjects",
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
      bottomNavigationBar: const BottomNav(
        currentIndex: 0,
        role: BottomNavRole.student,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _header(),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("dmc")
                  .where("studentId", isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _emptyState();
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final marks = int.tryParse(data['marks']?.toString() ?? '0') ?? 0;
                    final color = marks >= 80
                        ? const Color(0xFF388E3C)
                        : marks >= 60
                            ? const Color(0xFFF57C00)
                            : const Color(0xFFD32F2F);
                    return _dmcCard(data, color, index);
                  },
                );
              },
            ),
          ),
          // ✅ Single ad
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
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B1FA2), Color(0xFFAB47BC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: const Color(0xFF7B1FA2).withValues(alpha: 0.35),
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
              const Text("My DMC Results",
                  style: TextStyle(color: Colors.white, fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text("Your subject-wise marks overview",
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
                    Icon(Icons.menu_book_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text("Academic Results",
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

  Widget _dmcCard(Map<String, dynamic> data, Color color, int index) {
    final marks = data['marks']?.toString() ?? '0';
    final subject = data['subject']?.toString() ?? 'Subject';
    final grade = data['grade']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 4)),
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
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.menu_book_rounded, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subject,
                      style: const TextStyle(fontWeight: FontWeight.bold,
                          fontSize: 15, color: Color(0xFF1A237E))),
                  const SizedBox(height: 4),
                  Text("Marks: $marks${grade.isNotEmpty ? '  |  Grade: $grade' : ''}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(marks,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text("No DMC Found",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text("Your results will appear here",
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}