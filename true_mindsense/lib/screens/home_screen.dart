import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'entry_screen.dart';
import '../services/safety_service.dart'; // Importing Safety Service
import 'trends_screen.dart';
import 'package:true_mindsense/screens/settings_screen.dart';
import 'package:true_mindsense/screens/about/about_screen.dart';



class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('mindSenseBox');

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.08),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.teal.withOpacity(0.15),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/icons/mental-health2.png',
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("True MindSense",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                    SizedBox(height: 2),
                    Text("Your mental wellness tracking journal",
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Menu items
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.show_chart),
            title: const Text('Mood Trends'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TrendsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text("About"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
            },
          ),
          const Spacer(),

          ListTile(
            leading: const Icon(Icons.support_agent, color: Colors.red),
            title: const Text("Crisis Support",
                style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              SafetyService.showCrisisIntervention(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  ),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/mental-health2.png',
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              "True MindSense",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.teal),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent, color: Colors.red),
            tooltip: "Crisis Support",
            onPressed: () => SafetyService.showCrisisIntervention(context),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box box, widget) {
          if (box.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icons/mental-health2.png',
                    height: 80,
                    color: Colors.teal.withOpacity(0.3),
                    colorBlendMode: BlendMode.srcIn,
                  ),
                  const SizedBox(height: 16),
                  const Text("Start your journey.", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  TextButton.icon(
                    onPressed: () => SafetyService.showCrisisIntervention(context),
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    label: const Text("Need immediate help?", style: TextStyle(color: Colors.red)),
                  )
                ],
              ),
            );
          }

            final keys = box.keys.toList().reversed.toList();
            final entries = keys.map((k) => box.get(k)).toList();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final entry = entries[index];
              final String sentiment = entry['sentiment'] ?? 'Unknown';

          return InkWell(
            onTap: () => _showEntryDetailsSheet(context, box, key, entry),
            borderRadius: BorderRadius.circular(16),
            child: Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry['date'],
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                            _buildBadge(sentiment),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          entry['text'],
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EntryScreen()),
        ),
        label: const Text("Check In"),
        icon: const Icon(Icons.edit),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showEntryDetailsSheet(BuildContext context, Box box, int key, dynamic entry) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      final String date = (entry['date'] ?? '').toString();
      final String text = (entry['text'] ?? '').toString();
      final String sentiment = (entry['sentiment'] ?? 'Unknown').toString();

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                    ),
                    _buildBadge(sentiment),
                  ],
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SelectableText(
                      text,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text("Edit"),
                        onPressed: () {
                          Navigator.pop(context); // close sheet
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EntryScreen(
                                existingKey: key,
                                existingEntry: Map<String, dynamic>.from(entry),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: const Text("Delete"),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          final ok = await _confirmDelete(context);
                          if (!ok) return;

                          await box.delete(key);

                          if (context.mounted) {
                            Navigator.pop(context); // close sheet
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Entry deleted")),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete entry?"),
        content: const Text("This will permanently remove this entry."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  return result ?? false;
}
  Widget _buildBadge(String sentiment) {
    Color color;
    IconData icon;
    String label = sentiment.toUpperCase();

    if (label.contains("ANXIETY")) {
      color = Colors.purple;
      icon = Icons.waves;
    } else if (label.contains("DEPRESSION")) {
      color = const Color(0xFF2C3E50);
      icon = Icons.cloud_off;
    } else if (label.contains("NEGATIVE")) {
      color = Colors.deepOrange;
      icon = Icons.sentiment_dissatisfied;
    } else if (label.contains("POSITIVE")) {
      color = Colors.green;
      icon = Icons.sentiment_very_satisfied;
    } else {
      color = Colors.grey;
      icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
