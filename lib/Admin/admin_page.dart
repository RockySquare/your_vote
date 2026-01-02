import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'all_details.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void login(BuildContext context) async {
    try {
      // 🔐 Firebase auth check
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );

      // ✅ Correct mail & password → NEXT PAGE
      Navigator.push(context, MaterialPageRoute(builder: (_) => AllDetails()),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Email or Password wrong")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login"),
      backgroundColor: Colors.orangeAccent,),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(labelText: "Email"),
            ),
            SizedBox(height: 20),

            TextField(
              controller: passCtrl,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                login(context);},
              child: Text("Login",
                style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
