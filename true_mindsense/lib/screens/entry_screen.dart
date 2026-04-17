import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../services/classifier.dart';
import '../services/safety_service.dart'; // Importing Safety

class EntryScreen extends StatefulWidget {
  final int? existingKey;
  final Map<String, dynamic>? existingEntry;

  const EntryScreen({
    super.key,
    this.existingKey,
    this.existingEntry,
  });

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _textController = TextEditingController();
  final _box = Hive.box('mindSenseBox');
  final Classifier _classifier = Classifier();

  bool _isAnalyzing = false;

  @override
  void dispose() {
    _classifier.close();
    _textController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _textController.text = (widget.existingEntry!['text'] ?? '').toString();
    }  
  }

  void _analyzeAndSave() async {
    final text = _textController.text;
    if (text.trim().isEmpty) return;

    // --- Safety Check First ---
    if (SafetyService.isCrisisDetected(text)) {
      SafetyService.showCrisisIntervention(context);
      return;
    }

    setState(() => _isAnalyzing = true);

    // Running AI Inference on SERVER
    String prediction = await _classifier.classify(text);

    // Saving to Hive Database
   // Saving to Hive Database
    final now = DateTime.now();

    final data = {
      'text': text,
      'date': DateFormat('MMM d, yyyy - h:mm a').format(now),
      'sentiment': prediction,
      'timestampMs': now.millisecondsSinceEpoch,
      'timestamp': now.toIso8601String(),
    };

    if (widget.existingKey != null) {
      // Editing: overwrite existing entry
      await _box.put(widget.existingKey, data);
    } else {
      // adding new entry
      await _box.add(data);
    }

    setState(() => _isAnalyzing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Entry Saved. Detected: $prediction"),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existingKey == null ? "New Entry" : "Edit Entry")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              "True MindSense AI is listening...",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: "How are you feeling? (Your data stays on this phone)",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                "If you are in distress, you can click the button below to reach out.",
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => SafetyService.showCrisisIntervention(context),
                  icon: const Icon(Icons.support_agent, color: Colors.red),
                  tooltip: "Get Help",
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _analyzeAndSave,
                      icon: _isAnalyzing ? const SizedBox() : const Icon(Icons.psychology),
                      label: _isAnalyzing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                            widget.existingKey == null ? "Analyze Emotions" : "Update Entry",
                            style: const TextStyle(fontSize: 16),
                          ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
