import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ClosingAppScreen extends StatelessWidget {
  const ClosingAppScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('التطبيق مغلق')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [Lottie.asset('assets/images/close.json'),
          SizedBox(height: 10,),
          Text('$message',style: TextStyle(fontSize: 18),)],
      ),
    );
  }
}
