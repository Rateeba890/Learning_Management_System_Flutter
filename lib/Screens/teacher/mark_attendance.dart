import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/teacher_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class MarkAttendanceScreen extends StatefulWidget {
  // fromDrawer: true  → hamburger | fromDrawer: false → back button
  final bool fromDrawer;
  const MarkAttendanceScreen({super.key, this.fromDrawer = false});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  final FirebaseFirestore        _firestore   = FirebaseFirestore.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? selectedSection;
  String? selectedSession;
  Map<String, bool> attendance = {};
  bool _saving = false;

  final List<String> sections = ["CS-A", "CS-B", "CS-C"];
  final List<String> sessions = ["2021-2025", "2022-2026"];

  BannerAd? _bannerAd;
  bool      _adLoaded = false;
  AdSize?   _adSize;

  @override
  void initState() {
    super.initState();
    selectedSection = sections.first;
    selectedSession = sessions.first;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bannerAd == null) _loadBanner();
  }

  Future<void> _loadBanner() async {
    final w = MediaQuery.of(context).size.width.truncate();
    final adSize = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w);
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

  Future<void> _saveAttendance() async {
    setState(() => _saving = true);
    await _firestore.collection("attendance").add({
      "section" : selectedSection,
      "session" : selectedSession,
      "date"    : DateTime.now(),
      "records" : attendance,
    });
    setState(() { _saving = false; attendance = {}; });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content        : const Text("Attendance saved successfully ✓",
            style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.green,
        behavior       : SnackBarBehavior.floating,
        shape          : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key            : _scaffoldKey,
      backgroundColor: const Color(0xFFF4F7FA),
      drawer         : widget.fromDrawer ? const TeacherDrawer() : null,

      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation      : 0,
        centerTitle    : true,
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
        title: const Text("Mark Attendance",
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF42A5F5), Color(0xFF1565C0)]),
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
          // ── Gradient Banner ──
          _buildBanner(),

          // ── Filters ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                _dropdown(
                  title    : "Select Section",
                  value    : selectedSection,
                  items    : sections,
                  icon     : Icons.class_rounded,
                  color    : const Color(0xFFF57C00),
                  onChanged: (v) => setState(() {
                    selectedSection = v;
                    attendance.clear();
                  }),
                ),
                const SizedBox(height: 10),
                _dropdown(
                  title    : "Select Session",
                  value    : selectedSession,
                  items    : sessions,
                  icon     : Icons.calendar_today_rounded,
                  color    : const Color(0xFF1976D2),
                  onChanged: (v) => setState(() => selectedSession = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Section label + Mark All ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width : 4, height: 18,
                  decoration: BoxDecoration(
                    color       : AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                const Text("Students",
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize  : 15,
                        color     : Color(0xFF1A2340))),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    // Will mark all as present on next list build
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color       : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text("Mark All",
                            style: TextStyle(
                                color     : Colors.green,
                                fontSize  : 11,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Students list ──
          Expanded(child: _studentsList()),

          // ── Save button ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width : double.infinity,
              height: 52,
              child : ElevatedButton.icon(
                onPressed: _saving ? null : _saveAttendance,
                icon: _saving
                    ? const SizedBox(
                        width : 18, height: 18,
                        child : CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded, color: Colors.white),
                label: Text(
                  _saving ? "Saving..." : "MARK ATTENDANCE",
                  style: const TextStyle(
                      color        : Colors.white,
                      fontWeight   : FontWeight.bold,
                      fontSize     : 15,
                      letterSpacing: 0.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor        : AppColors.primaryBlue,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation  : 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
            child: const Icon(Icons.how_to_reg_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Attendance System",
                    style: TextStyle(
                        color     : Colors.white,
                        fontSize  : 17,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 3),
                Text("Mark & save daily student attendance",
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String            title,
    required String?           value,
    required List<String>      items,
    required IconData          icon,
    required Color             color,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding   : const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border      : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color    : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset   : const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding   : const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color       : color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value,
                hint : Text(title,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 14)),
                style: const TextStyle(
                    color: Color(0xFF1A2340), fontSize: 14),
                items: items
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentsList() {
    if (selectedSection == null || selectedSession == null) {
      return const Center(child: Text("Select section & session"));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role",    isEqualTo: "student")
          .where("section", isEqualTo: selectedSection)
          .where("session", isEqualTo: selectedSession)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline_rounded,
                    size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("No students found",
                    style: TextStyle(
                        color    : Colors.grey.shade500,
                        fontSize : 15,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }

        final students = snapshot.data!.docs;

        return ListView.builder(
          padding    : const EdgeInsets.fromLTRB(16, 0, 16, 10),
          itemCount  : students.length,
          itemBuilder: (context, index) {
            final data    = students[index].data() as Map<String, dynamic>;
            final id      = students[index].id;
            final present = attendance[id] ?? false;

            return Container(
              margin    : const EdgeInsets.only(bottom: 10),
              padding   : const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color       : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border      : Border.all(
                  color: present
                      ? Colors.green.withOpacity(0.3)
                      : Colors.grey.shade100,
                ),
                boxShadow: [
                  BoxShadow(
                    color    : present
                        ? Colors.green.withOpacity(0.06)
                        : Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset   : const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width : 44, height: 44,
                    decoration: BoxDecoration(
                      color       : present
                          ? Colors.green.withOpacity(0.12)
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.person_rounded,
                        color: present ? Colors.green : Colors.blue,
                        size : 24),
                  ),
                  const SizedBox(width: 12),
                  // Name & ID
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data["name"] ?? "No Name",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize  : 14,
                                color     : Color(0xFF1A2340))),
                        const SizedBox(height: 3),
                        Text("ID: ${data["registrationId"] ?? "N/A"}",
                            style: TextStyle(
                                color  : Colors.grey.shade500,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color       : present
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      present ? "Present" : "Absent",
                      style: TextStyle(
                          color     : present ? Colors.green : Colors.red,
                          fontSize  : 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Toggle switch
                  Switch(
                    value             : present,
                    activeColor       : Colors.green,
                    inactiveThumbColor: Colors.grey.shade400,
                    onChanged         : (val) =>
                        setState(() => attendance[id] = val),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}