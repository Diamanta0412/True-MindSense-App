import 'package:flutter/material.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Important Disclaimer"),
        backgroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
True MindSense is not a replacement for professional mental health care.

The AI predictions are provided for self-reflection purposes only and should not be considered medical advice or diagnosis.

If you are experiencing distress, crisis, or thoughts of self-harm, please seek immediate professional help.

Use the Crisis Support feature within the app to access appropriate support resources.
''',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
        ),
      ),
    );
  }
}
