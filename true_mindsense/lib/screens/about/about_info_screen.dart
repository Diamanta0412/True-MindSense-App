import 'package:flutter/material.dart';

class AboutInfoScreen extends StatelessWidget {
  const AboutInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About True MindSense"),
        backgroundColor: Colors.teal,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
True MindSense is a mental health companion designed to help users reflect on their emotional state through simple daily check-ins.

Users can write how they feel in their own words. The app analyzes the text and classifies it into one of four emotion categories:
• Anxiety
• Depression
• Negative
• Positive

This supports emotional self-awareness and helps users notice patterns in their mental health over time.

The Mood Trends section visualizes changes across selected periods (such as 7 or 30 days), helping users understand whether their emotional state is improving, stable, or declining.

True MindSense is designed to encourage reflection and proactive mental wellbeing habits.

IMPORTANT:
True MindSense is not a replacement for professional mental health care!
If you are experiencing distress, crisis, or thoughts of self-harm, please seek immediate professional help.

Use the Crisis Support feature within the app to access appropriate support resources!
''',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
        ),
      ),
    );
  }
}
