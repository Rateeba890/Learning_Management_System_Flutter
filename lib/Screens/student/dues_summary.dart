import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/services/ad_service.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';
import 'package:flutter_application_2/widgets/student_drawer.dart';

class DuesSummaryScreen extends StatefulWidget {
  const DuesSummaryScreen({super.key});

  @override
  State<DuesSummaryScreen> createState() => _DuesSummaryScreenState();
}

class _DuesSummaryScreenState extends State<DuesSummaryScreen> {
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
        title: const Text("Financial Status",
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
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
          final total = data['dues_total']?.toString() ?? "0";
          final status = data['dues_status']?.toString() ?? "Paid";
          final List payments = data['dues_schedule'] ?? [];
          final isPaid = status == "Paid";

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _header(total, status, isPaid),
                      const SizedBox(height: 20),
                      _sectionHeader("Payment Schedule", Icons.payment_rounded,
                          const Color(0xFF1976D2)),
                      const SizedBox(height: 12),
                      if (payments.isEmpty)
                        _emptyState()
                      else
                        ...payments.map((p) {
                          final map = p as Map<String, dynamic>? ?? {};
                          return _paymentCard(map);
                        }),
                      const SizedBox(height: 20),
                    ],
                  ),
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
          );
        },
      ),
    );
  }

  Widget _header(String total, String status, bool isPaid) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPaid
                  ? [const Color(0xFF388E3C), const Color(0xFF66BB6A)]
                  : [const Color(0xFFD32F2F), const Color(0xFFEF5350)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: (isPaid ? const Color(0xFF388E3C) : const Color(0xFFD32F2F))
                    .withValues(alpha: 0.35),
                blurRadius: 16, offset: const Offset(0, 6),
              ),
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
                  const Text("Financial Status",
                      style: TextStyle(color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text("Check your fee and dues details",
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox("Total Dues", "Rs. $total",
                            Icons.account_balance_wallet_rounded),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statBox("Status", status,
                            isPaid ? Icons.verified_rounded : Icons.warning_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(width: 4, height: 20,
          decoration: BoxDecoration(color: color,
              borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 15,
            fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _paymentCard(Map<String, dynamic> map) {
    final amount = map['amount']?.toString() ?? '';
    final date = map['date']?.toString() ?? '';
    final paid = map['paid'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(
            color: paid ? const Color(0xFF388E3C) : const Color(0xFFD32F2F),
            width: 4)),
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
              child: const Icon(Icons.payment_rounded,
                  color: Color(0xFF1976D2), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Rs. $amount",
                      style: const TextStyle(fontWeight: FontWeight.bold,
                          fontSize: 15, color: Color(0xFF1A237E))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text("Due: $date",
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (paid ? const Color(0xFF388E3C) : const Color(0xFFD32F2F))
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(paid ? "Paid" : "Due",
                  style: TextStyle(
                    color: paid ? const Color(0xFF388E3C) : const Color(0xFFD32F2F),
                    fontWeight: FontWeight.bold, fontSize: 12,
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 50, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text("No Payment Schedule Found",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}