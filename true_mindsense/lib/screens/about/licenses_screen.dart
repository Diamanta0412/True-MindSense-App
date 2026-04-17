import 'package:flutter/material.dart';

class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Licenses & Credits"),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              "Icon Credits",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            const Text(
              "Mental health animated icons created by Freepik - Flaticon",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            const SelectableText(
              "https://www.flaticon.com/free-animated-icons/mental-health",
              style: TextStyle(color: Colors.teal, height: 1.4),
            ),
            const SizedBox(height: 14),

            const Text(
              "Mental health icons created by Freepik - Flaticon",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            const SelectableText(
              "https://www.flaticon.com/free-icons/mental-health",
              style: TextStyle(color: Colors.teal, height: 1.4),
            ),

            const SizedBox(height: 24),

            const Text(
              "Open-source Licenses",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            const Text(
              "This app uses open-source Flutter packages and TensorFlow-based AI tools.\n\n"
              "For full license information, use the system license view below.",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
              onPressed: () {
                showLicensePage(
                  context: context,
                  applicationName: "True MindSense",
                  applicationLegalese: "© 2026 True MindSense (Dissertation Project)",
                );
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text("View Flutter Package Licenses"),
            ),
          ],
        ),
      ),
    );
  }
}
