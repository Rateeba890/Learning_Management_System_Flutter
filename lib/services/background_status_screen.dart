import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BackgroundStatusScreen extends StatelessWidget {
  const BackgroundStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Background Logs")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("system_logs")
            .orderBy("time", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No logs yet"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();

              final timestamp = data["time"];
              String timeText = "";

              if (timestamp != null) {
                timeText = timestamp.toDate().toString();
              }

              return ListTile(
                leading: const Icon(Icons.sync),
                title: Text(data["message"] ?? ""),
                subtitle: Text(timeText),
              );
            },
          );
        },
      ),
    );
  }
}