import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PartyVote extends StatelessWidget {
  const PartyVote({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Party Vote Count"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("votes")
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No votes yet"));
          }

          // ---- COUNT PARTY VOTES ----
          final Map<String, int> partyCounts = {};

          for (var doc in snapshot.data!.docs) {
            final party = doc['party'];
            partyCounts[party] = (partyCounts[party] ?? 0) + 1;
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: partyCounts.entries.map((entry) {
              return Card(
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.how_to_vote),
                  title: Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Text(
                      entry.value.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
