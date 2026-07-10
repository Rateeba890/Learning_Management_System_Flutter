import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/admin_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

import 'package:flutter_application_2/Screens/admin/view_dmc.dart';
import 'package:flutter_application_2/Screens/admin/block_account.dart';
import 'package:flutter_application_2/Screens/admin/add_student_screen.dart';
import 'package:flutter_application_2/Screens/admin/add_teacher.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── AD ──
  BannerAd? _bannerAd;
  bool      _adLoaded = false;
  AdSize?   _adSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bannerAd == null) _loadBanner();
  }

  Future<void> _loadBanner() async {
    // Adaptive banner = exact screen width, no gaps
    final screenWidth = MediaQuery.of(context).size.width.truncate();

    final adSize =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            screenWidth);

    if (adSize == null) return;
    _adSize = adSize;

    _bannerAd = BannerAd(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111' // ← replace with real id
          : 'ca-app-pub-3940256099942544/2934735716',
      size    : adSize,
      request : const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _adLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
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

  // ── SYSTEM LOG TEST ──
  Future<void> _testSystemLog() async {
    try {
      await _firestore.collection("system_logs").add({
        "message": "MANUAL TEST SUCCESS FROM ADMIN DASHBOARD",
        "time"   : FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      _showSnack("✅ System Log Saved Successfully", Colors.green);
    } catch (e) {
      if (!mounted) return;
      _showSnack("❌ Error saving log: $e", Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content        : Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior       : SnackBarBehavior.floating,
        shape          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin         : const EdgeInsets.all(16),
      ),
    );
  }

  void _navigateTo(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  // ════════════════════════════════════════════════
  //  BUILD
  // ════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),

      // ── APP BAR ──
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle    : true,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation      : 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
              ),
            ),
          ),
        ),
      ),

      drawer: const AdminDrawer(),

      // ══════════════════════════════════════════════
      //  BOTTOM NAV + FULL WIDTH AD BELOW IT
      // ══════════════════════════════════════════════
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Bottom Navigation Bar
          const BottomNav(
            currentIndex: 0,
            role        : BottomNavRole.admin,
          ),

          // 2. Full-width adaptive ad — zero padding, edge to edge
          if (_bannerAd != null && _adLoaded && _adSize != null)
            SizedBox(
              width : double.infinity,
              height: _adSize!.height.toDouble(),
              child : AdWidget(ad: _bannerAd!),
            ),
        ],
      ),

      // ── BODY ──
      body: Column(
        children: [
          // Fixed Welcome Card (does NOT scroll)
          Container(
            width  : double.infinity,
            color  : const Color(0xFFF4F7FA),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child  : _buildWelcomeCard(),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _testLogButton(),
                  const SizedBox(height: 24),
                  _buildStatsSection(),
                  const SizedBox(height: 24),
                  _buildQuickActions(),
                  const SizedBox(height: 24),
                  _buildRecentUsers(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  WELCOME CARD
  // ════════════════════════════════════════════════
  Widget _buildWelcomeCard() {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin : Alignment.topLeft,
          end   : Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color    : Colors.blue.withValues(alpha: 0.3),
            blurRadius: 12,
            offset   : const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome Admin 👋",
                  style: TextStyle(
                      color     : Colors.white,
                      fontSize  : 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Manage users and monitor system activity",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color       : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Admin Panel",
                    style: TextStyle(
                        color     : Colors.white,
                        fontSize  : 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding   : const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.admin_panel_settings,
                color: Colors.white, size: 40),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  TEST LOG BUTTON
  // ════════════════════════════════════════════════
  Widget _testLogButton() {
    return SizedBox(
      width : double.infinity,
      height: 50,
      child : ElevatedButton.icon(
        onPressed: _testSystemLog,
        icon : const Icon(Icons.terminal, color: Colors.white),
        label: const Text(
          "TEST SYSTEM LOG",
          style: TextStyle(
              fontSize  : 15,
              fontWeight: FontWeight.bold,
              color     : Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade600,
          elevation       : 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  STATS
  // ════════════════════════════════════════════════
  Widget _buildStatsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data!.docs;
        int students = 0, teachers = 0, admins = 0;
        for (var u in users) {
          final d = u.data() as Map<String, dynamic>;
          if (d['role'] == 'student') students++;
          if (d['role'] == 'teacher') teachers++;
          if (d['role'] == 'admin')   admins++;
        }
        return Row(
          children: [
            Expanded(
              child: _statCard("Students", students,
                  const Color(0xFF1976D2), const Color(0xFFE3F2FD),
                  Icons.school),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard("Teachers", teachers,
                  const Color(0xFFF57C00), const Color(0xFFFFF3E0),
                  Icons.person),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard("Admins", admins,
                  const Color(0xFF388E3C), const Color(0xFFE8F5E9),
                  Icons.admin_panel_settings),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
      String title, int value, Color color, Color bg, IconData icon) {
    return Container(
      padding   : const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color    : Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset   : const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding   : const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child     : Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            "$value",
            style: TextStyle(
                fontSize  : 22,
                fontWeight: FontWeight.bold,
                color     : color),
          ),
          const SizedBox(height: 3),
          Text(title,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  QUICK ACTIONS
  // ════════════════════════════════════════════════
  Widget _buildQuickActions() {
    final actions = [
      {
        'icon'  : Icons.person_add,
        'label' : 'Add Student',
        'color' : const Color(0xFF1976D2),
        'bg'    : const Color(0xFFE3F2FD),
        'screen': const AddStudentScreen(),
      },
      {
        'icon'  : Icons.group_add,
        'label' : 'Add Teacher',
        'color' : const Color(0xFF388E3C),
        'bg'    : const Color(0xFFE8F5E9),
        'screen': const AddTeacherScreen(),
      },
      {
        'icon'  : Icons.description,
        'label' : 'View DMC',
        'color' : const Color(0xFF00796B),
        'bg'    : const Color(0xFFE0F2F1),
        'screen': const ViewDMCScreen(),
      },
      {
        'icon'  : Icons.lock_outline,
        'label' : 'Block Account',
        'color' : const Color(0xFF455A64),
        'bg'    : const Color(0xFFECEFF1),
        'screen': const BlockAccountsScreen(),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel("Quick Actions"),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap  : true,
          physics     : const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount  : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing : 12,
            childAspectRatio: 1.6,
          ),
          itemCount  : actions.length,
          itemBuilder: (context, i) {
            final item = actions[i];
            return _actionCard(
              icon : item['icon']   as IconData,
              label: item['label']  as String,
              color: item['color']  as Color,
              bg   : item['bg']     as Color,
              onTap: () => _navigateTo(item['screen'] as Widget),
            );
          },
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData     icon,
    required String       label,
    required Color        color,
    required Color        bg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap       : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color       : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color    : Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset   : const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding   : const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: bg, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize  : 13,
                      color     : Color(0xFF2D3748)),
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  size: 12, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  RECENT USERS
  // ════════════════════════════════════════════════
  Widget _buildRecentUsers() {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color    : Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset   : const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel("Recent Users"),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('users')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final users = snapshot.data!.docs;
              if (users.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child  : Center(child: Text("No recent users found")),
                );
              }
              return Column(
                children: users.map((doc) {
                  final data      = doc.data() as Map<String, dynamic>;
                  final role      = data['role'] ?? 'unknown';
                  final roleColor = role == 'student'
                      ? Colors.blue
                      : role == 'teacher'
                          ? Colors.orange
                          : Colors.green;
                  return Container(
                    margin    : const EdgeInsets.only(bottom: 10),
                    padding   : const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color       : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border      : Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              roleColor.withValues(alpha: 0.15),
                          child: Icon(Icons.person, color: roleColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'] ?? "Unknown User",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize  : 14),
                              ),
                              Text(
                                data['email'] ?? "No Email",
                                style: const TextStyle(
                                    color  : Colors.grey,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color       : roleColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            role,
                            style: TextStyle(
                                color     : roleColor,
                                fontSize  : 11,
                                fontWeight: FontWeight.bold),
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

  // ════════════════════════════════════════════════
  //  HELPERS
  // ════════════════════════════════════════════════
  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width : 4,
          height: 20,
          decoration: BoxDecoration(
            color       : AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize  : 18,
            fontWeight: FontWeight.bold,
            color     : Color(0xFF1A237E),
          ),
        ),
      ],
    );
  }
}