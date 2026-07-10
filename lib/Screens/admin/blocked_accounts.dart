import 'package:flutter/material.dart';
import 'package:flutter_application_2/constants/app_colors.dart';
import 'package:flutter_application_2/widgets/admin_drawer.dart';

class BlockedAccountsScreen extends StatefulWidget {
  const BlockedAccountsScreen({super.key});

  @override
  State<BlockedAccountsScreen> createState() => _BlockedAccountsScreenState();
}

class _BlockedAccountsScreenState extends State<BlockedAccountsScreen> 
{
  final List<Map<String, String>> blockedUsers = [
    {"name": "Ali Khan", "id": "FA21-BCS-001", "reason": "Fee Default"},
    {"name": "Sara Ahmed", "id": "FA21-BCS-045", "reason": "Misconduct"},
    {"name": "Usman Sheikh", "id": "FA22-BCS-112", "reason": "Attendance Low"},
  ];

  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Welcome Admin"),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      drawer: const AdminDrawer(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderBanner(),
              const SizedBox(height: 30),

              // --- Detailed List Area ---
              const Padding(
                padding: EdgeInsets.only(left: 5, bottom: 8),
                child: Text("Accounts List", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                  border: Border.all(color: Colors.red.shade50),
                ),
                child: Column(
                  children: blockedUsers.map((user) => _buildBlockedUserTile(user)).toList(),
                ),
              ),

              const SizedBox(height: 35),

              // --- Action Button (Jo maine add kiya hai) ---
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Unblock logic implementation
                  },
                  icon: const Icon(Icons.lock_open),
                  label: const Text("UNBLOCK ALL ACCOUNTS", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent, // Red for blocked theme
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 5,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- 4. Styled GO BACK Button ---
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                      label: const Text(
                        "GO BACK", 
                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue.shade700,
                        side: BorderSide(color: Colors.blue.shade300, width: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget to build each user row in the box
  Widget _buildBlockedUserTile(Map<String, String> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: Colors.red.shade400, width: 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user['name']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              Text(user['id']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(5)),
            child: Text(user['reason']!, style: TextStyle(fontSize: 10, color: Colors.red.shade900, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Header Banner Function
  Widget _buildHeaderBanner() {
    return Container(
      margin: const EdgeInsets.all(5),
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 10),
          Text(
            "Blocked Accounts",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            "View and manage blocked user accounts",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

}
