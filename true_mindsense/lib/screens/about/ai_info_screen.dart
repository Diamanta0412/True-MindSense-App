import 'package:flutter/material.dart';

class AIInfoScreen extends StatelessWidget {
  const AIInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI & Research"),
        backgroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
This application uses a fine-tuned BERT (Bidirectional Encoder Representations from Transformers) model for text classification.

The AI model was trained and evaluated as part of an academic dissertation exploring the use of Artificial Intelligence in mental health self-monitoring applications.

The model processes user-written text and predicts one of four categories:
• Anxiety
• Depression
• Negative
• Positive

Important:
This AI does not provide medical diagnosis. It is intended as a reflective tool to support emotional awareness and mood tracking.
''',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
        ),
      ),
    );
  }
}
