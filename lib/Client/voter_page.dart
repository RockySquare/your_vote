import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:your_vote/CountViewPage/acs_page.dart';
import '../CountViewPage/district_vote_page.dart';
import '../Admin/admin_page.dart';
import 'list_page.dart';

class VoterPage extends StatefulWidget {
  const VoterPage({super.key});

  @override
  State<VoterPage> createState() => _VoterPageState();
}

class _VoterPageState extends State<VoterPage> {
  final _formKey = GlobalKey<FormState>();

  String? district, aadhaar, voterId, ac;
  String? selectedParty;
  String verificationId = "";

  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// ---------------- DATA ----------------
  final Map<String, List<Map<String, String>>> data = {
    "Erode": [
      {"aadhaar": "900100200301", "voterId": "TN/09/001234", "ac": "Erode East - AC105"},
      {"aadhaar": "900100200302", "voterId": "TN/09/001235", "ac": "Erode West - AC106"},
    ],
    "Coimbatore": [
      {"aadhaar": "900200300401", "voterId": "TN/10/002101", "ac": "Coimbatore North - AC120"},
      {"aadhaar": "900200300402", "voterId": "TN/10/002102", "ac": "Coimbatore South - AC121"},
    ],
    "Salem": [
      {"aadhaar": "900300400501", "voterId": "TN/11/003301", "ac": "Salem North - AC090"},
      {"aadhaar": "900300400502", "voterId": "TN/11/003302", "ac": "Salem South - AC091"},
    ],
  };

  List<Map<String, String>> get list =>
      district == null ? [] : data[district]!;

  void apply(Map<String, String> d) {
    aadhaar = d['aadhaar'];
    voterId = d['voterId'];
    ac = d['ac'];
  }

  /// ---------------- CHECK ALREADY VOTED ----------------
  Future<bool> isAlreadyVoted(String aadhaar) async {
    final query = await firestore
        .collection("votes")
        .where("aadhaar", isEqualTo: aadhaar)
        .limit(1)
        .get();

    return query.docs.isNotEmpty;
  }

  /// ---------------- SUBMIT ----------------
  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedParty == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Please select a party"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final alreadyVoted = await isAlreadyVoted(aadhaar!);

    if (alreadyVoted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ This Aadhaar has already voted"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    sendOtp();
  }

  /// ---------------- OTP ----------------
  void sendOtp() async {
    await auth.verifyPhoneNumber(
      phoneNumber: "+91${phoneController.text}",
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message ?? "OTP failed")));
      },
      codeSent: (vid, _) {
        verificationId = vid;
        showOtpDialog();
      },
      codeAutoRetrievalTimeout: (vid) {
        verificationId = vid;
      },
    );
  }

  void verifyOtp() async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.text,
      );

      await auth.signInWithCredential(credential);

      final voteData = {
        "district": district,
        "aadhaar": aadhaar,
        "voterId": voterId,
        "ac": ac,
        "party": selectedParty,
        "phone": phoneController.text,
        "votedAt": FieldValue.serverTimestamp(),
      };

      await firestore.collection("votes").add(voteData);

      Navigator.pop(context); // close OTP dialog

      // ✅ MOVE TO NEXT PAGE
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ListPage( aadhaar: aadhaar!,),),);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Invalid OTP"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  void showOtpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("OTP Verification",
        style: TextStyle(color: Colors.green),),
        content: TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter OTP"),
        ),
        actions: [
          TextButton(onPressed: verifyOtp, child: Text("Verify",
              style: TextStyle(color: Colors.indigo)))
        ],
      ),
    );
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: Image.asset('assets/logo.jpg'),
        actions: [
          IconButton(onPressed: (){
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PartyVote()),);
          },
              icon: Icon(Icons.bar_chart, size: 40,)),
          IconButton(onPressed: (){
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DistrictVotesPage()),);
          },
              icon: Icon(Icons.how_to_vote_rounded, size: 40,)),
          IconButton(onPressed: (){
           Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()),);
          },
              icon: Icon(Icons.list, size: 40,))
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              DropdownButtonFormField(
                decoration: const InputDecoration(labelText: "District"),
                validator: (v) => v == null ? "Select district" : null,
                items: data.keys
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    district = v;
                    aadhaar = voterId = ac = null;
                  });
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField(
                decoration: const InputDecoration(labelText: "Aadhaar"),
                validator: (v) => v == null ? "Select Aadhaar" : null,
                value: aadhaar,
                items: list
                    .map((e) => DropdownMenuItem(
                  value: e['aadhaar'],
                  child: Text(e['aadhaar']!),
                ))
                    .toList(),
                onChanged: (v) {
                  final d = list.firstWhere((e) => e['aadhaar'] == v);
                  setState(() => apply(d));
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField(
                decoration: const InputDecoration(labelText: "Voter ID"),
                validator: (v) => v == null ? "Select Voter ID" : null,
                value: voterId,
                items: list
                    .map((e) => DropdownMenuItem(
                  value: e['voterId'],
                  child: Text(e['voterId']!),
                ))
                    .toList(),
                onChanged: (v) {
                  final d = list.firstWhere((e) => e['voterId'] == v);
                  setState(() => apply(d));
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField(
                decoration: const InputDecoration(labelText: "AC"),
                validator: (v) => v == null ? "Select AC" : null,
                value: ac,
                items: list
                    .map((e) => DropdownMenuItem(
                  value: e['ac'],
                  child: Text(e['ac']!),
                ))
                    .toList(),
                onChanged: (v) {
                  final d = list.firstWhere((e) => e['ac'] == v);
                  setState(() => apply(d));
                },
              ),

              const SizedBox(height: 20),
              const Text("Select Party", style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold)),

              RadioListTile(
                title: const Text('🐉 ABCD'),
                value: '🐉 ABCD',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),
              RadioListTile(
                title: const Text('🐦 EFGH'),
                value: '🐦 EFGH',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),
              RadioListTile(
                title: const Text('🍀 IJKL'),
                value: '🍀 IJKL',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),
              RadioListTile(
                title: const Text('🍄 MNOP'),
                value: '🍄 MNOP',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),
              RadioListTile(
                title: const Text('🐚 QRST'),
                value: '🐚 QRST',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),
              RadioListTile(
                title: const Text('NONE'),
                value: 'NONE',
                groupValue: selectedParty,
                onChanged: (v) => setState(() => selectedParty = v),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: (v) =>
                v == null || v.length != 10 ? "Enter valid mobile number" : null,
                decoration: const InputDecoration(
                  labelText: "Mobile Number",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: submitForm,
                  child: const Text("Submit Vote",
                    style: TextStyle(color: Colors.white),),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/*
* flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/logo.png"
  min_sdk_android: 21*/