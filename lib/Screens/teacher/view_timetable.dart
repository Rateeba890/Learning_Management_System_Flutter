import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/teacher_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class TeacherWeeklyTimetable extends StatefulWidget {
  const TeacherWeeklyTimetable({super.key});

  @override
  State<TeacherWeeklyTimetable> createState() => _TeacherWeeklyTimetableState();
}

class _TeacherWeeklyTimetableState extends State<TeacherWeeklyTimetable> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<String> days = ["Monday","Tuesday","Wednesday","Thursday","Friday"];

  String? selectedSection;
  String? selectedSession;

  // ✅ FIXED — fetch ALL timetable docs, not filtered by "for"
  Stream<QuerySnapshot> get timetableStream =>
      _firestore.collection("timetable").snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "Weekly Timetable",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const TeacherDrawer(),
      bottomNavigationBar: const BottomNav(
        currentIndex: 1,
        role: BottomNavRole.teacher,
      ),
      body: Column(
        children: [
          _buildFixedHeader(),
          _buildFilters(),
          Expanded(child: _buildWeeklyView()),
        ],
      ),
    );
  }

  Widget _buildFixedHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_month, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Weekly Schedule",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  "Filter by section and session",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<QuerySnapshot>(
        stream: timetableStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✅ SAFE field access
          Set<String> sections = {};
          Set<String> sessions = {};

          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            if (data.containsKey("section") && data["section"] != null) {
              sections.add(data["section"].toString());
            }
            if (data.containsKey("session") && data["session"] != null) {
              sessions.add(data["session"].toString());
            }
          }

          // ✅ Auto-select first value
          if (selectedSection == null && sections.isNotEmpty) {
            selectedSection = sections.first;
          }
          if (selectedSession == null && sessions.isNotEmpty) {
            selectedSession = sessions.first;
          }

          return Column(
            children: [
              _dropdown(
                hint: "Select Section",
                icon: Icons.group,
                color: Colors.orange,
                items: sections.toList(),
                value: selectedSection,
                onChanged: (val) => setState(() => selectedSection = val),
              ),
              const SizedBox(height: 10),
              _dropdown(
                hint: "Select Session",
                icon: Icons.calendar_today,
                color: Colors.blue,
                items: sessions.toList(),
                value: selectedSession,
                onChanged: (val) => setState(() => selectedSession = val),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dropdown({
    required String hint,
    required IconData icon,
    required Color color,
    required List<String> items,
    required String? value,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: items.contains(value) ? value : null,
                hint: Text(hint,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 14)),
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

  Widget _buildWeeklyView() {
    if (selectedSection == null || selectedSession == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_alt_outlined,
                size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text("Select filters to view timetable",
                style: TextStyle(color: Colors.grey.shade400)),
          ],
        ),
      );
    }

    // ✅ FIXED — no "for" filter, just section + session
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("timetable")
          .where("section", isEqualTo: selectedSection)
          .where("session", isEqualTo: selectedSession)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  "No timetable found for\n$selectedSection — $selectedSession",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: days.map((day) {
            final dayClasses = docs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              // ✅ SAFE day field access
              return data.containsKey("day") &&
                  data["day"]?.toString() == day;
            }).toList();

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Day header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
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
                          day,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "${dayClasses.length} class${dayClasses.length != 1 ? 'es' : ''}",
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (dayClasses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.event_busy,
                              size: 16, color: Colors.grey.shade400),
                          const SizedBox(width: 8),
                          Text("No class scheduled",
                              style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 13)),
                        ],
                      ),
                    )
                  else
                    ...dayClasses.map((doc) {
                      // ✅ SAFE field access everywhere
                      final data = doc.data() as Map<String, dynamic>;
                      final subject = data["subject"]?.toString() ?? "N/A";
                      final time = data["time"]?.toString() ?? "N/A";
                      final room = data["room"]?.toString() ?? "N/A";

                      return Container(
                        margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.book,
                                  color: AppColors.primaryBlue, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    subject,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time,
                                          size: 12, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(time,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey)),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.room,
                                          size: 12, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text("Room $room",
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 4),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}