import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/admin_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class EditStudentProfile extends StatefulWidget {
  const EditStudentProfile({super.key});

  @override
  State<EditStudentProfile> createState() => _EditStudentProfileState();
}

class _EditStudentProfileState extends State<EditStudentProfile>
    with SingleTickerProviderStateMixin {

  // ── State ──
  String? selectedSession;
  String? selectedSection;
  String? selectedStudentId;
  bool    _updated   = false;
  bool    _isLoading = false;

  final TextEditingController    _infoController = TextEditingController();
  final FirebaseFirestore        _firestore      = FirebaseFirestore.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey    = GlobalKey<ScaffoldState>();

  // ── Animation ──
  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  // ── Ad ──
  BannerAd? _bannerAd;
  bool      _adLoaded = false;
  AdSize?   _adSize;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync   : this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bannerAd == null) _loadBanner();
  }

  Future<void> _loadBanner() async {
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
    _fadeCtrl.dispose();
    _infoController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  // ── UPDATE ──
  Future<void> _updateProfile() async {
    if (selectedStudentId == null) {
      _showSnack("Please select a student first", Colors.orange);
      return;
    }
    setState(() => _isLoading = true);

    await _firestore.collection("users").doc(selectedStudentId).update({
      "profileInfo": _infoController.text.trim(),
      "updatedAt"  : Timestamp.now(),
    });

    setState(() {
      _updated   = true;
      _isLoading = false;
    });

    if (!mounted) return;
    _showSnack("Profile updated successfully ✓", Colors.green);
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

  // ════════════════════════════════════════════════
  //  BUILD
  // ════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key            : _scaffoldKey,
      backgroundColor: const Color(0xFFF4F6FB),

      // ── DRAWER ──
      drawer: const AdminDrawer(),

      // ── APP BAR — no back button ──
      appBar: _buildAppBar(),

      // ── BOTTOM NAV + AD (your existing BottomNav widget) ──
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Your existing BottomNav widget
          const BottomNav(
            currentIndex: 1, // "Students" tab active
            role        : BottomNavRole.admin,
          ),

          // Full-width adaptive ad below nav bar
          if (_bannerAd != null && _adLoaded && _adSize != null)
            SizedBox(
              width : double.infinity,
              height: _adSize!.height.toDouble(),
              child : AdWidget(ad: _bannerAd!),
            ),
        ],
      ),

      // ── BODY ──
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            // Gradient banner
            _buildBanner(),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel("Filter Students"),
                    const SizedBox(height: 10),
                    _dropdown(
                      title    : "Select Session",
                      value    : selectedSession,
                      items    : const ["2021-2025", "2022-2026"],
                      icon     : Icons.calendar_today_rounded,
                      color    : const Color(0xFF1976D2),
                      onChanged: (v) => setState(() => selectedSession = v),
                    ),
                    const SizedBox(height: 10),
                    _dropdown(
                      title    : "Select Section",
                      value    : selectedSection,
                      items    : const ["CS-A", "CS-B", "CS-C"],
                      icon     : Icons.class_rounded,
                      color    : const Color(0xFFF57C00),
                      onChanged: (v) => setState(() => selectedSection = v),
                    ),
                    const SizedBox(height: 10),
                    _studentDropdown(),

                    if (selectedStudentId != null) ...[
                      const SizedBox(height: 24),
                      _sectionLabel("Student Profile"),
                      const SizedBox(height: 10),
                      _profileCard(),
                    ],

                    const SizedBox(height: 24),
                    _sectionLabel("Update Information"),
                    const SizedBox(height: 10),
                    _inputBox(),
                    const SizedBox(height: 20),
                    _updateButton(),

                    if (_updated)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.check_circle,
                                color: Colors.green, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Profile updated successfully!",
                              style: TextStyle(
                                  color     : Colors.green,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    // ← NO ad here anymore
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  APP BAR — hamburger menu only, NO back button
  // ════════════════════════════════════════════════
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primaryBlue,
      foregroundColor: Colors.white,
      elevation      : 0,
      centerTitle    : true,
      automaticallyImplyLeading: false, // ← removes default back button
      leading: IconButton(
        icon     : const Icon(Icons.menu_rounded, color: Colors.white),
        tooltip  : "Open Menu",
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: const Text(
        "Edit Student Profile",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      // ← NO actions (back button removed)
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
    );
  }

  // ════════════════════════════════════════════════
  //  GRADIENT BANNER
  // ════════════════════════════════════════════════
  Widget _buildBanner() {
    return Container(
      width    : double.infinity,
      padding  : const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
            child: const Icon(Icons.manage_accounts_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Student Management",
                  style: TextStyle(
                      color     : Colors.white,
                      fontSize  : 17,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 3),
                Text(
                  "Filter, view & update student profiles",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  SECTION LABEL
  // ════════════════════════════════════════════════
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

  // ════════════════════════════════════════════════
  //  DROPDOWN
  // ════════════════════════════════════════════════
  Widget _dropdown({
    required String            title,
    required List<String>      items,
    required String?           value,
    required Color             color,
    required IconData          icon,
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
                hint : Text(title,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 14)),
                value: value,
                style: const TextStyle(
                    color: Color(0xFF1A2340), fontSize: 14),
                items: items
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  STUDENT DROPDOWN
  // ════════════════════════════════════════════════
  Widget _studentDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection("users").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8),
              child  : CircularProgressIndicator(),
            ),
          );
        }

        final students = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data.containsKey('role') && data['role'] == 'student';
        }).toList();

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
                  color       : Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_search_rounded,
                    color: Colors.green, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint : Text("Select Student",
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 14)),
                    value: selectedStudentId,
                    style: const TextStyle(
                        color: Color(0xFF1A2340), fontSize: 14),
                    items: students.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(data['name'] ?? "No Name"),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setState(() => selectedStudentId = val),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ════════════════════════════════════════════════
  //  PROFILE CARD
  // ════════════════════════════════════════════════
  Widget _profileCard() {
    if (selectedStudentId == null) return const SizedBox();

    return FutureBuilder<DocumentSnapshot>(
      future: _firestore.collection("users").doc(selectedStudentId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        return Container(
          width    : double.infinity,
          padding  : const EdgeInsets.all(18),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width : 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                        begin : Alignment.topLeft,
                        end   : Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.person,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['name'] ?? 'Unknown',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize  : 16,
                              color     : Color(0xFF1A2340)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          data['email'] ?? '',
                          style: TextStyle(
                              color  : Colors.grey.shade500,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color       : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Active",
                      style: TextStyle(
                          color     : Colors.green,
                          fontSize  : 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              _infoRow(Icons.badge_rounded, "Role",
                  data['role'] ?? 'N/A', Colors.purple),
              if (data['profileInfo'] != null &&
                  data['profileInfo'].toString().isNotEmpty)
                _infoRow(Icons.info_outline_rounded, "Info",
                    data['profileInfo'], Colors.blue),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(
      IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding   : const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color       : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(width: 10),
          Text(
            "$label: ",
            style: TextStyle(
                color     : Colors.grey.shade500,
                fontSize  : 13,
                fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  color     : Color(0xFF1A2340),
                  fontSize  : 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  INPUT BOX
  // ════════════════════════════════════════════════
  Widget _inputBox() {
    return Container(
      padding   : const EdgeInsets.all(14),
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
      child: TextField(
        controller: _infoController,
        maxLines  : 4,
        style     : const TextStyle(fontSize: 14, color: Color(0xFF1A2340)),
        decoration: InputDecoration(
          hintText : "Write updated student information here...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          border   : InputBorder.none,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child  : Icon(Icons.edit_rounded,
                color: Colors.grey.shade400, size: 18),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════
  //  UPDATE BUTTON
  // ════════════════════════════════════════════════
  Widget _updateButton() {
    return SizedBox(
      width : double.infinity,
      height: 52,
      child : ElevatedButton.icon(
        onPressed: _isLoading ? null : _updateProfile,
        icon: _isLoading
            ? const SizedBox(
                width : 18,
                height: 18,
                child : CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.save_rounded, color: Colors.white),
        label: Text(
          _isLoading ? "Updating..." : "UPDATE PROFILE",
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
          shadowColor: AppColors.primaryBlue.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}