import 'package:flutter/material.dart';
import '../Client/voter_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset('assets/logo.jpg'),
                SizedBox(height: 30,),

                Text('Welcome',
                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold ,
                      fontSize: 24),
                ),
                SizedBox(height: 30,),

                Text('Election Commission of India',
                  style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold ,
                      fontSize: 24),
                ),
                SizedBox(height: 30,),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: Text('Enter',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => VoterPage()));
                  },
                ),
                SizedBox(height: 15,),
              ],
            )),
      ),
    );
  }
}
