import 'package:flutter/material.dart';

import 'about_info_screen.dart';
import 'ai_info_screen.dart';
import 'disclaimer_screen.dart';
import 'licenses_screen.dart';
import 'privacy_policy_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String logoPath = "assets/icons/mental-health2.png";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About"),
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _HeaderCard(logoPath: logoPath),
          const SizedBox(height: 12),

          
          _buildTile(
            context,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                logoPath,
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            title: "About True MindSense",
            subtitle: "What the app is and how it helps",
            page: const AboutInfoScreen(),
          ),

          _buildTile(
            context,
            icon: Icons.psychology,
            title: "AI & Research",
            subtitle: "How the emotion AI classifier works",
            page: const AIInfoScreen(),
          ),

          _buildTile(
            context,
            icon: Icons.privacy_tip_outlined,
            title: "Privacy Policy",
            subtitle: "How your data is handled",
            page: const PrivacyPolicyScreen(),
          ),

          
          _buildTile(
            context,
            icon: Icons.warning_amber_rounded,
            title: "Important Disclaimer",
            subtitle: "This app is not medical advice",
            page: const DisclaimerScreen(),
          ),

          _buildTile(
            context,
            icon: Icons.article_outlined,
            title: "Licenses & Credits",
            subtitle: "Open-source + icon attributions",
            page: const LicensesScreen(),
          ),
        ],
      ),
    );
  }

  
  Widget _buildTile(
    BuildContext context, {
    IconData? icon,
    Widget? leading,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: leading ?? Icon(icon, color: Colors.teal),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String logoPath;
  const _HeaderCard({required this.logoPath});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                logoPath,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.spa, color: Colors.teal, size: 28),
                  );
                },
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "True MindSense",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "A mental health companion for tracking moods and feelings.",
                    style: TextStyle(color: Colors.black54, height: 1.25),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
