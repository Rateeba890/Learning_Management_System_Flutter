import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/admin_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class ViewDMCScreen extends StatefulWidget {
  final bool openedFromDrawer;
  const ViewDMCScreen({super.key, this.openedFromDrawer = false});

  @override
  State<ViewDMCScreen> createState() => _ViewDMCScreenState();
}

class _ViewDMCScreenState extends State<ViewDMCScreen> {
  String? selectedSession;
  String? selectedSection;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ Key defined here in State — NOT inside build()
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // ✅ Always assign the key
      backgroundColor: const Color(0xFFF0F4FF),

      // ✅ Real AdminDrawer attached only when opened from drawer
      drawer: widget.openedFromDrawer ? const AdminDrawer() : null,

      appBar: AppBar(
        automaticallyImplyLeading: false, // ✅ Disable Flutter's auto back button
        leading: widget.openedFromDrawer
            ? IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer(); // ✅ Opens drawer via key
                },
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
        title: const Text(
          "View DMC",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      bottomNavigationBar: BottomNav(
        currentIndex: 0,
        role: BottomNavRole.admin,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 16),
            _dropdownRow(),
            const SizedBox(height: 16),
            _resultsLabel(),
            const SizedBox(height: 8),
            Expanded(child: _studentList()),
          ],
        ),
      ),
    );
  }

  // ─── Header Banner ───────────────────────────────────────────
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
          BoxShadow(
            color: const Color(0xFF1976D2).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -10,
            bottom: -20,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Student DMC Dashboard",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Filter students by session & section",
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _statBadge("📚", "Students"),
                  const SizedBox(width: 10),
                  _statBadge("🎓", "3 Sections"),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBadge(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ─── Dropdowns ───────────────────────────────────────────────
  Widget _dropdownRow() {
    return Row(
      children: [
        Expanded(
          child: _dropdown(
            "Session",
            ["2021-2025", "2022-2026"],
            selectedSession,
            const Color(0xFF1976D2),
            (v) => setState(() => selectedSession = v),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _dropdown(
            "Section",
            ["CS-A", "CS-B", "CS-C"],
            selectedSection,
            const Color(0xFFF57C00),
            (v) => setState(() => selectedSection = v),
          ),
        ),
      ],
    );
  }

  Widget _dropdown(
    String hint,
    List<String> items,
    String? value,
    Color accentColor,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(
              hint,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: accentColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: Text(
                "Select $hint",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down,
                  color: accentColor, size: 20),
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Results Label ────────────────────────────────────────────
  Widget _resultsLabel() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final count = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final matchSession =
              selectedSession == null || selectedSession == data["session"];
          final matchSection =
              selectedSection == null || selectedSection == data["section"];
          return matchSession && matchSection;
        }).length;

        return Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "Showing $count student${count != 1 ? 's' : ''}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF37474F),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── Student List ─────────────────────────────────────────────
  Widget _studentList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF1976D2)),
          );
        }

        final filtered = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final matchSession =
              selectedSession == null || selectedSession == data["session"];
          final matchSection =
              selectedSection == null || selectedSection == data["section"];
          return matchSession && matchSection;
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  "No students found",
                  style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  "Try changing the filters",
                  style: TextStyle(
                      color: Colors.grey.shade400, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final data = filtered[index].data() as Map<String, dynamic>;
            final colors = [
              const Color(0xFF1976D2),
              const Color(0xFF42A5F5),
              const Color(0xFF1565C0),
              const Color(0xFF0288D1),
            ];
            final accentColor = colors[index % colors.length];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  left: BorderSide(color: accentColor, width: 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person_rounded,
                          color: accentColor, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data["name"] ?? "No Name",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            data["email"] ?? "",
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _infoChip(
                                  Icons.calendar_today_rounded,
                                  data["session"] ?? "N/A",
                                  const Color(0xFFE3F2FD),
                                  const Color(0xFF1976D2)),
                              const SizedBox(width: 8),
                              _infoChip(
                                  Icons.group_rounded,
                                  data["section"] ?? "N/A",
                                  const Color(0xFFFFF3E0),
                                  const Color(0xFFF57C00)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "View",
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _infoChip(
      IconData icon, String label, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 10,
                color: iconColor,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}