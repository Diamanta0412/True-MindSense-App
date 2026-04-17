import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        backgroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
Privacy Policy

True MindSense is designed to support mental health reflection and emotional awareness.

What data is collected:
• Journal/check-in text entered by the user
• The app’s emotion prediction result (Anxiety/Depression/Negative/Positive)
• A timestamp for mood trends visualization

How data is stored:
• Mood entries are stored locally on the device (e.g., using local storage such as Hive).
• This data stays on the user’s device unless the user deletes the app or clears data.

AI processing:
• The emotion prediction is generated through an AI model.
• In the implementation phase, AI may be processed either on-device or via a locally hosted inference service during development/testing.

What we do NOT do:
• We do not sell user data.
• We do not use data for advertising.
• We do not share personal entries with third parties.

User control:
• Users can delete entries from inside the app (if enabled).
• Users can delete all data by uninstalling the app.

Disclaimer:
True MindSense is not a medical device and does not provide diagnosis.
If you are in crisis, please use the Crisis Support section to seek help.

Last updated: February 2026
''',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
        ),
      ),
    );
  }
}
