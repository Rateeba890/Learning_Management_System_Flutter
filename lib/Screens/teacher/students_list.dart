import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/teacher_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class StudentsListScreen extends StatefulWidget {
  final bool fromDrawer;
  const StudentsListScreen({super.key, this.fromDrawer = false});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  final FirebaseFirestore        _firestore   = FirebaseFirestore.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? selectedSection;
  String? selectedSession;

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
        title: const Text("Students List",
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
            child: Row(
              children: [
                Expanded(child: _sessionDropdown()),
                const SizedBox(width: 10),
                Expanded(child: _sectionDropdown()),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Section label + count ──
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
                const Text("Student Records",
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize  : 15,
                        color     : Color(0xFF1A2340))),
                const Spacer(),
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection("users")
                      .where("role", isEqualTo: "student")
                      .snapshots(),
                  builder: (context, snap) {
                    final count = snap.hasData
                        ? snap.data!.docs.where((doc) {
                            final d = doc.data() as Map<String, dynamic>;
                            final ms = selectedSession == null ||
                                d["session"] == selectedSession;
                            final mc = selectedSection == null ||
                                d["section"] == selectedSection;
                            return ms && mc;
                          }).length
                        : 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color       : AppColors.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text("$count students",
                          style: TextStyle(
                              color     : AppColors.primaryBlue,
                              fontSize  : 12,
                              fontWeight: FontWeight.w700)),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Grid ──
          Expanded(child: _studentsList()),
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
            child: const Icon(Icons.groups_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Students Dashboard",
                    style: TextStyle(
                        color     : Colors.white,
                        fontSize  : 17,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 3),
                Text("Filter & view students by session & section",
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessionDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final sessions = snapshot.data!.docs
            .map((e) =>
                (e.data() as Map<String, dynamic>)["session"]?.toString())
            .whereType<String>()
            .toSet()
            .toList();
        return _dropdownWidget(
          sessions, selectedSession,
          Icons.calendar_today_rounded, "Session",
          const Color(0xFF1976D2),
          (v) => setState(() => selectedSession = v),
        );
      },
    );
  }

  Widget _sectionDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final sections = snapshot.data!.docs
            .map((e) =>
                (e.data() as Map<String, dynamic>)["section"]?.toString())
            .whereType<String>()
            .toSet()
            .toList();
        return _dropdownWidget(
          sections, selectedSection,
          Icons.class_rounded, "Section",
          const Color(0xFFF57C00),
          (v) => setState(() => selectedSection = v),
        );
      },
    );
  }

  Widget _dropdownWidget(
    List<String>       items,
    String?            value,
    IconData           icon,
    String             hint,
    Color              color,
    Function(String?)  onChanged,
  ) {
    return Container(
      padding   : const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border      : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color    : Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset   : const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value    : value,
                isExpanded: true,
                hint     : Text(hint,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 13)),
                style    : const TextStyle(
                    color: Color(0xFF1A2340), fontSize: 13),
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
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final students = snapshot.data!.docs.where((doc) {
          final d  = doc.data() as Map<String, dynamic>;
          final ms = selectedSession == null || d["session"] == selectedSession;
          final mc = selectedSection == null || d["section"] == selectedSection;
          return ms && mc;
        }).toList();

        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("No students found",
                    style: TextStyle(
                        color    : Colors.grey.shade500,
                        fontSize : 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text("Try changing the filters",
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 13)),
              ],
            ),
          );
        }

        final colors = [
          const Color(0xFF1976D2), const Color(0xFF388E3C),
          const Color(0xFF00796B), const Color(0xFFF57C00),
          const Color(0xFF7B1FA2),
        ];

        return GridView.builder(
          padding    : const EdgeInsets.fromLTRB(16, 4, 16, 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount  : 2,
            childAspectRatio: 0.9,
            crossAxisSpacing: 12,
            mainAxisSpacing : 12,
          ),
          itemCount  : students.length,
          itemBuilder: (context, index) {
            final data  = students[index].data() as Map<String, dynamic>;
            final color = colors[index % colors.length];
            return Container(
              padding   : const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color       : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color    : Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset   : const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width : 50, height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                        begin : Alignment.topLeft,
                        end   : Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        _initials(data["name"] ?? "?"),
                        style: const TextStyle(
                            color     : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize  : 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(data["name"] ?? "Student",
                      textAlign: TextAlign.center,
                      maxLines : 1,
                      overflow : TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize  : 13,
                          color     : Color(0xFF1A2340))),
                  const SizedBox(height: 3),
                  Text("ID: ${data["registrationId"] ?? "N/A"}",
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 11)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color       : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      data["section"] ?? "N/A",
                      style: TextStyle(
                          fontSize  : 10,
                          color     : color,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(data["session"] ?? "",
                      style: TextStyle(
                          color    : color,
                          fontSize : 10,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(" ");
    if (parts.length >= 2) return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return "?";
  }
}