import 'dart:io';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';
import 'package:flutter_application_2/services/api_service.dart';
import 'package:flutter_application_2/services/log_service.dart';
import 'package:flutter_application_2/widgets/student_drawer.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String studentName = "Student";
  String _quote = "Keep learning every day!";
  String _quoteAuthor = "Unknown";
  bool _quoteLoading = true;

  BannerAd? _bannerAd;
  bool _adLoaded = false;
  AdSize? _adSize;

  @override
  void initState() {
    super.initState();

    developer.Timeline.startSync('StudentDashboard.initState');

    // Use Future.wait so all 3 run together but are properly awaited
    Future.wait([
      _loadStudent(),
      _loadQuote(),
      ApiService.fetchUserProfile('student_profile'),
    ]).then((_) {
      developer.Timeline.finishSync();
    });

    // Log dashboard open — runs immediately, no await needed here
    _logDashboardOpen();
  }

  // Separate method so we can properly await LogService
  Future<void> _logDashboardOpen() async {
    await LogService.log(
      'StudentDashboard opened',
      name: 'StudentDashboard',
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bannerAd == null) _loadBanner();
  }

  Future<void> _loadBanner() async {
    final screenWidth = MediaQuery.of(context).size.width.truncate();
    final adSize = await AdSize
        .getCurrentOrientationAnchoredAdaptiveBannerAdSize(screenWidth);
    if (adSize == null) return;
    _adSize = adSize;
    _bannerAd = BannerAd(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716',
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _adLoaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _loadStudent() async {
    developer.Timeline.startSync('StudentDashboard.loadStudent');
    try {
      final snapshot = await _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty && mounted) {
        setState(
            () => studentName = snapshot.docs.first["name"] ?? "Student");
      }

      await LogService.log(
        'Student data loaded: $studentName',
        name: 'StudentDashboard',
      );
    } catch (e) {
      await LogService.log(
        'Student load error: $e',
        name: 'StudentDashboard',
        level: 1000,
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }

  Future<void> _loadQuote() async {
    developer.Timeline.startSync('StudentDashboard.loadQuote');
    if (mounted) setState(() => _quoteLoading = true);
    try {
      final result = await ApiService.fetchMotivationalQuote();
      if (mounted) {
        setState(() {
          _quote = result['quote']!;
          _quoteAuthor = result['author']!;
          _quoteLoading = false;
        });

        await LogService.log(
          'Quote displayed: $_quote — $_quoteAuthor',
          name: 'StudentDashboard',
        );
      }
    } catch (e) {
      await LogService.log(
        'Quote load error: $e',
        name: 'StudentDashboard',
        level: 1000,
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),

      appBar: AppBar(
        title: const Text("Student Dashboard",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF42A5F5), Color(0xFF1565C0)]),
            ),
          ),
        ),
      ),

      drawer: const StudentDrawer(),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BottomNav(currentIndex: 0, role: BottomNavRole.student),
          if (_bannerAd != null && _adLoaded && _adSize != null)
            SizedBox(
              width: double.infinity,
              height: _adSize!.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
        ],
      ),

      body: Column(
        children: [
          Container(
            color: const Color(0xFFF4F7FA),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _buildWelcomeCard(),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuoteCard(),
                  const SizedBox(height: 24),
                  _buildStatsSection(),
                  const SizedBox(height: 24),
                  _buildRecentActivity(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, $studentName 👋",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Track your progress and stay motivated",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text("Student Panel",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 40),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A237E).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.format_quote_rounded,
                    color: Colors.amber, size: 20),
              ),
              const SizedBox(width: 10),
              const Text("Daily Motivation",
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              GestureDetector(
                onTap: _loadQuote,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _quoteLoading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded,
                          color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _quoteLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : Text(
                  '"$_quote"',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.6,
                  ),
                ),
          const SizedBox(height: 12),
          if (!_quoteLoading)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "— $_quoteAuthor",
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        return Row(
          children: [
            Expanded(
              child: _statCard("My Subjects", "View", const Color(0xFF1976D2),
                  const Color(0xFFE3F2FD), Icons.menu_book_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard("Attendance", "View", const Color(0xFFF57C00),
                  const Color(0xFFFFF3E0), Icons.how_to_reg_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard("Classmates", "$count", const Color(0xFF388E3C),
                  const Color(0xFFE8F5E9), Icons.people_rounded),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
      String title, String value, Color color, Color bg, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 3),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel("Recent Classes"),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('classes').limit(5).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.class_outlined,
                            size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        Text("No classes yet",
                            style:
                                TextStyle(color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F2FD),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.class_rounded,
                              color: Color(0xFF1976D2), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data["subject"] ?? "No Subject",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF1A237E))),
                              const SizedBox(height: 3),
                              Text(
                                  "${data["time"] ?? ''} | ${data["section"] ?? ''}",
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(text,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E))),
      ],
    );
  }
}