import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AllDetails extends StatelessWidget {
  const AllDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel - Voters List"),
        backgroundColor: Colors.orange,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("votes")
            .orderBy("votedAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No voters found", style: TextStyle(fontSize: 16)),
            );
          }

          // 🔹 GROUP BY DISTRICT
          final Map<String, List<QueryDocumentSnapshot>> districtMap = {};

          for (var doc in snapshot.data!.docs) {
            final district = doc['district'];
            districtMap.putIfAbsent(district, () => []);
            districtMap[district]!.add(doc);
          }

          return ListView(
            children: districtMap.entries.map((entry) {
              final district = entry.key;
              final voters = entry.value;

              return ExpansionTile(
                title: Text(
                  district,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                children: voters.asMap().entries.map((e) {
                  final index = e.key;
                  final data = e.value;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    elevation: 4,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Text(
                          (index + 1).toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        "Aadhaar: ${data['aadhaar']}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Voter ID : ${data['voterId']}"),
                          Text("AC : ${data['ac']}"),
                          Text("Party : ${data['party']}"),
                          Text("Mobile : ${data['phone']}"),
                          Text(
                            "Voted At : ${data['votedAt'] == null ? '-' : data['votedAt'].toDate()}",
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
