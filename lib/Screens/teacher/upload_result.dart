import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/teacher_drawer.dart';
import 'package:flutter_application_2/widgets/bottom_nav.dart';

class UploadResultScreen extends StatefulWidget {
  const UploadResultScreen({super.key});

  @override
  State<UploadResultScreen> createState() => _UploadResultScreenState();
}

class _UploadResultScreenState extends State<UploadResultScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedSession;
  String? selectedSection;

  final List<String> sessions = ["2021-2025", "2022-2026"];
  final List<String> sections = ["CS-A", "CS-B", "CS-C"];
  final List<String> subjects = [
    "Mobile App",
    "Software Eng.",
    "Comp. Arch.",
    "Operating Sys."
  ];

  Map<String, TextEditingController> marksControllers = {};
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    selectedSession = sessions.first;
    selectedSection = sections.first;
  }

  Future<void> uploadResults(
      List<QueryDocumentSnapshot> students) async {
    setState(() => _isUploading = true);
    try {
      for (var student in students) {
        // ✅ SAFE — use data map instead of direct field access
        final data = student.data() as Map<String, dynamic>;
        final name = data["name"]?.toString() ?? "Unknown";

        for (var subject in subjects) {
          String key = "${student.id}_$subject";
          await _firestore.collection("results").add({
            "studentId": student.id,
            "name": name,  // ✅ FIXED — was student["name"] which crashes
            "session": selectedSession,
            "section": selectedSection,
            "subject": subject,
            "marks": marksControllers[key]?.text ?? "0",
            "timestamp": DateTime.now(),
          });
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Result Successfully Uploaded"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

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
          "Upload Result",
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
          _buildDropdowns(),
          Expanded(child: _buildStudentsList()),
          _buildUploadButton(),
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
            child: const Icon(Icons.upload_file,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Upload Student Results",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  "Enter marks for each subject",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdowns() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _dropdown("Session", Icons.calendar_today, Colors.blue,
              sessions, selectedSession,
              (val) => setState(() => selectedSession = val)),
          const SizedBox(height: 10),
          _dropdown("Section", Icons.group, Colors.orange, sections,
              selectedSection,
              (val) => setState(() => selectedSection = val)),
        ],
      ),
    );
  }

  Widget _dropdown(
      String label,
      IconData icon,
      Color color,
      List<String> items,
      String? value,
      Function(String?) onChanged) {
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
                value: value,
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

  Widget _buildStudentsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .where("session", isEqualTo: selectedSession)
          .where("section", isEqualTo: selectedSection)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final students = snapshot.data!.docs;

        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline,
                    size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("No students found",
                    style:
                        TextStyle(color: Colors.grey.shade400)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            // ✅ SAFE field access
            final data = student.data() as Map<String, dynamic>;
            final name = data["name"]?.toString() ?? "No Name";
            final email = data["email"]?.toString() ?? "";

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
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryBlue
                        .withValues(alpha: 0.12),
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  subtitle: Text(
                    email,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey),
                  ),
                  children: subjects.map((subject) {
                    String key = "${student.id}_$subject";
                    marksControllers[key] ??=
                        TextEditingController();
                    return Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Colors.grey.shade200),
                        ),
                        child: TextField(
                          controller: marksControllers[key],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: subject,
                            prefixIcon: const Icon(Icons.grade,
                                color: AppColors.primaryBlue,
                                size: 18),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 14),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUploadButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _isUploading
              ? null
              : () async {
                  final snapshot = await _firestore
                      .collection("users")
                      .where("role", isEqualTo: "student")
                      .where("session", isEqualTo: selectedSession)
                      .where("section", isEqualTo: selectedSection)
                      .get();
                  await uploadResults(snapshot.docs);
                },
          icon: _isUploading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Icon(Icons.cloud_upload, color: Colors.white),
          label: Text(
            _isUploading ? "Uploading..." : "UPLOAD RESULT",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            disabledBackgroundColor: Colors.grey.shade300,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
        ),
      ),
    );
  }
}