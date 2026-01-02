import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:your_vote/CountViewPage/partyvote.dart';

class DistrictVotesPage extends StatelessWidget {
  const DistrictVotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orangeAccent,
        title: const Text("District Wise Votes"),
          actions: [
          IconButton(onPressed: (){
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PartyVote()),);
            },
              icon: Icon(Icons.person, size: 40,)),]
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
            return const Center(child: Text("No votes available"));
          }

          // GROUP BY DISTRICT
          final Map<String, List<QueryDocumentSnapshot>> grouped = {};

          for (var doc in snapshot.data!.docs) {
            final district = doc['district'];
            grouped.putIfAbsent(district, () => []);
            grouped[district]!.add(doc);
          }

          return ListView(
            children: grouped.entries.map((entry) {
              return ExpansionTile(
                title: Text(
                  entry.key,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                children: entry.value.map((vote) {
                  return ListTile(
                    leading: const Icon(Icons.how_to_vote),
                    title: Text(vote['ac']),
                    subtitle: Text("Party: ${vote['party']}"),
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
