import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SafetyService {
  // 1. Detecting Keywords
  static final List<String> _triggerWords = [
    'suicid', 'suicide','kill myself', 'end it all', 'want to die', 
    'hurt myself', 'no point living', 'better off dead', "don't want to live", 
    'do not want to live', 'want to dissapear'
  ];

  static bool isCrisisDetected(String text) {
    String lower = text.toLowerCase();
    for (var word in _triggerWords) {
      if (lower.contains(word)) return true;
    }
    return false;
  }

  static Future<void> _makeCall(String number) async {
    final Uri launchUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  // 2. The Intervention Dialog appears
  static void showCrisisIntervention(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.volunteer_activism, color: Colors.teal, size: 28),
            SizedBox(width: 10),
            // Wrapping the text in flexible to prevent overflow
            Flexible(
              child: Text(
                "Let's pause for a moment",
                overflow: TextOverflow.visible, 
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "It sounds like you are carrying a very heavy burden right now. You do not have to carry it alone.",
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              
              // --- Proactive Suggestion (Grounding Technique) ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Try this 5-4-3-2-1 Grounding Technique:", 
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                    SizedBox(height: 8),
                    Text("👀 5 things you can see"),
                    Text("✋ 4 things you can touch"),
                    Text("👂 3 things you can hear"),
                    Text("👃 2 things you can smell"),
                    Text("👅 1 thing you can taste"),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "If the pain feels overwhelming, please let someone listen and talk to you. It's free and confidential.",
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          // Coping/Contact Buttons
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                onPressed: () => _makeCall("116123"),
                icon: const Icon(Icons.phone),
                label: const Text("Call Samaritans (24/7 Free)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _makeCall("111"),
                icon: const Icon(Icons.medical_services),
                label: const Text("Call NHS 111"),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => _makeCall("999"),
                icon: const Icon(Icons.warning),
                label: const Text("Emergency (999)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[100],
                  foregroundColor: Colors.red[900],
                  elevation: 0,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("I'm feeling a bit better now", style: TextStyle(color: Colors.grey)),
              ),
            ],
          )
        ],
      ),
    );
  }
}