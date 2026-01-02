import 'package:flutter/material.dart';

class ThankPage extends StatefulWidget {
  const ThankPage({super.key});

  @override
  State<ThankPage> createState() => _ThankPageState();
}

class _ThankPageState extends State<ThankPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Thank You',
          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold ,
              fontSize: 30),
        ),
      ),
    );
  }
}
