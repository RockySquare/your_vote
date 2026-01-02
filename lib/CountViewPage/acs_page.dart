import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PartyVote extends StatelessWidget {
  const PartyVote({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AC Wise Party Vote Count"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("votes").snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No votes yet"));
          }

          /// -------- GROUP BY AC → PARTY → COUNT --------
          final Map<String, Map<String, int>> acPartyCounts = {};

          for (var doc in snapshot.data!.docs) {
            final ac = doc['ac'];
            final party = doc['party'];

            acPartyCounts.putIfAbsent(ac, () => {});
            acPartyCounts[ac]![party] =
                (acPartyCounts[ac]![party] ?? 0) + 1;
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: acPartyCounts.entries.map((acEntry) {
              final acName = acEntry.key;
              final partyMap = acEntry.value;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ExpansionTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(
                    acName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: partyMap.entries.map((partyEntry) {
                    return ListTile(
                      leading: const Icon(Icons.how_to_vote),
                      title: Text(
                        partyEntry.key,
                        style: const TextStyle(fontSize: 16),
                      ),
                      trailing: CircleAvatar(
                        backgroundColor: Colors.indigo,
                        child: Text(
                          partyEntry.value.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
