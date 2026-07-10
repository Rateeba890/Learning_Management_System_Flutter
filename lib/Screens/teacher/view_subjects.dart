import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/teacher_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class ViewSubjectsScreen extends StatefulWidget {
  final bool fromDrawer;
  const ViewSubjectsScreen({super.key, this.fromDrawer = false});

  @override
  State<ViewSubjectsScreen> createState() => _ViewSubjectsScreenState();
}

class _ViewSubjectsScreenState extends State<ViewSubjectsScreen> {
  final FirebaseFirestore        _firestore   = FirebaseFirestore.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map<String, dynamic>? selectedSubject;

  BannerAd? _bannerAd;
  bool      _adLoaded = false;
  AdSize?   _adSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bannerAd == null) _loadBanner();
  }

  Future<void> _loadBanner() async {
    final w = MediaQuery.of(context).size.width.truncate();
    final adSize =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w);
    if (adSize == null) return;
    _adSize = adSize;
    _bannerAd = BannerAd(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716',
      size    : adSize,
      request : const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded      : (_) { if (mounted) setState(() => _adLoaded = true); },
        onAdFailedToLoad: (ad, _) { ad.dispose(); _bannerAd = null; },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key            : _scaffoldKey,
      backgroundColor: const Color(0xFFF4F7FA),
      drawer         : widget.fromDrawer ? const TeacherDrawer() : null,

      appBar: AppBar(
        backgroundColor          : AppColors.primaryBlue,
        foregroundColor          : Colors.white,
        elevation                : 0,
        centerTitle              : true,
        automaticallyImplyLeading: false,
        leading: widget.fromDrawer
            ? IconButton(
                icon     : const Icon(Icons.menu_rounded, color: Colors.white),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : IconButton(
                icon     : const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
        title: const Text(
          "View Subjects",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BottomNav(currentIndex: 1, role: BottomNavRole.teacher),
          if (_bannerAd != null && _adLoaded && _adSize != null)
            SizedBox(
              width : double.infinity,
              height: _adSize!.height.toDouble(),
              child : AdWidget(ad: _bannerAd!),
            ),
        ],
      ),

      body: Column(
        children: [
          _buildBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel("Assigned Subjects"),
                  const SizedBox(height: 14),
                  _subjectList(),
                  if (selectedSubject != null) ...[
                    const SizedBox(height: 24),
                    _sectionLabel("Subject Details"),
                    const SizedBox(height: 14),
                    _subjectDetails(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Banner ──
  Widget _buildBanner() {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin : Alignment.centerLeft,
          end   : Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding   : const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color       : Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.menu_book_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Subject Management",
                  style: TextStyle(
                      color     : Colors.white,
                      fontSize  : 17,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 3),
                Text(
                  "View & manage your assigned curriculum",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Label ──
  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width : 4,
          height: 18,
          decoration: BoxDecoration(
            color       : AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize  : 15,
              color     : Color(0xFF1A2340)),
        ),
      ],
    );
  }

  // ── Subject List ──
  Widget _subjectList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection("subjects").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.menu_book_rounded,
                      size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    "No subjects assigned yet",
                    style: TextStyle(
                        color    : Colors.grey.shade500,
                        fontSize : 15,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        }

        final colors = [
          const Color(0xFF1976D2),
          const Color(0xFF388E3C),
          const Color(0xFF00796B),
          const Color(0xFFF57C00),
          const Color(0xFF7B1FA2),
        ];

        return Column(
          children: docs.asMap().entries.map((entry) {
            final i        = entry.key;
            final data     = entry.value.data() as Map<String, dynamic>;
            final color    = colors[i % colors.length];
            final isSelected = selectedSubject?["code"] == data["code"];

            return GestureDetector(
              onTap: () => setState(() => selectedSubject = data),
              child: Container(
                margin    : const EdgeInsets.only(bottom: 12),
                padding   : const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color       : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryBlue
                        : Colors.grey.shade100,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color    : isSelected
                          ? AppColors.primaryBlue.withOpacity(0.10)
                          : Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset   : const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width : 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color       : isSelected
                            ? AppColors.primaryBlue
                            : color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.book_rounded,
                        color: isSelected ? Colors.white : color,
                        size : 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data["title"] ?? "",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize  : 14,
                                color     : isSelected
                                    ? AppColors.primaryBlue
                                    : const Color(0xFF1A2340)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data["code"] ?? "",
                            style: TextStyle(
                                color  : Colors.grey.shade500,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_ios_rounded,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : Colors.grey.shade400,
                      size : isSelected ? 20 : 14,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // ── Subject Details ──
  Widget _subjectDetails() {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border      : Border.all(color: Colors.blue.shade50),
        boxShadow: [
          BoxShadow(
            color    : Colors.blue.withOpacity(0.07),
            blurRadius: 14,
            offset   : const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(Icons.numbers_rounded, "Course Code",
              selectedSubject!["code"] ?? "N/A", Colors.blue),
          const Divider(height: 20),
          _detailRow(Icons.schedule_rounded, "Credit Hours",
              selectedSubject!["creditHours"] ?? "N/A", Colors.orange),
          const Divider(height: 20),
          _detailRow(Icons.school_rounded, "Semester",
              selectedSubject!["semester"] ?? "N/A", Colors.green),
          const Divider(height: 20),
          _detailRow(Icons.category_rounded, "Category",
              selectedSubject!["category"] ?? "N/A", Colors.purple),
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding   : const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color       : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
              color    : Colors.grey.shade500,
              fontSize : 13,
              fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize  : 14,
              color     : Color(0xFF1A2340)),
        ),
      ],
    );
  }
}