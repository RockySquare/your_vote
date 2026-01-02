import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../Greeting/tpage.dart';

class ListPage extends StatelessWidget {
  final String aadhaar;

  const ListPage({super.key, required this.aadhaar});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Voter Profile"),
        backgroundColor: Colors.green[400],
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text('Exit',
                  style: TextStyle(fontWeight: FontWeight.bold)))
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("votes")
            .where("aadhaar", isEqualTo: aadhaar).limit(1).snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No voting data found",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final data = snapshot.data!.docs.first;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 5,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  profileTile("District", data["district"]),
                  profileTile("Aadhaar", data["aadhaar"]),
                  profileTile("Voter ID", data["voterId"]),
                  profileTile("AC Number", data["ac"]),
                  profileTile("Voted Party", data["party"]),
                  profileTile("Mobile", data["phone"]),
                  profileTile(
                    "Voted Time",
                    data["votedAt"] == null
                        ? "-"
                        : data["votedAt"].toDate().toString(),
                  ),

                  SizedBox(height: 10,),
                  Center(
                    child: Text('Thank You',
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold ,
                          fontSize: 30),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget profileTile(String title, String value) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(value),
    );
  }
}
