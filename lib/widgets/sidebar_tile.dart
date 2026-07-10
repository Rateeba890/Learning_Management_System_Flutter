import 'package:flutter/material.dart';

class SidebarTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isActive;

  const SidebarTile({
    super.key,
    required this.title,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.5)),
          color: isActive ? Colors.grey.shade200 : Colors.transparent,
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
