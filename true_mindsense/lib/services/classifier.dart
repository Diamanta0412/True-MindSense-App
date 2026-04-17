import 'dart:convert';
import 'package:http/http.dart' as http;

/// Calling FastAPI server for inference.
///
/// (Android Emulator):
/// - http://10.0.2.2:8000 instead of http://127.0.0.1:8000
///   because 10.0.2.2 maps to computer "localhost" from the emulator.
///
///  When using HTTPS (for future):
/// - We need to have a real certificate (ngrok, Cloudflare tunnel, etc.)

class Classifier {
  // - Emulator: http://10.0.2.2:8000
  // - Real phone on same Wi-Fi: http://<IP>:8000    - Not tried yet
  static const String _baseUrl = "http://10.0.2.2:8000";

  // API endpoint (adjusting if the server uses a different route)
  static const String _predictPath = "/predict";

  // Optional fallback labels (only used if server doesn't return a label)
  static const List<String> _labels = [
    "Anxiety",
    "Depression",
    "Negative",
    "Positive"
  ];

  bool _ready = true; // the server-based classifier is ready

  Future<String> classify(String rawText) async {
    if (!_ready) return "Loading...";

    try {
      final uri = Uri.parse("$_baseUrl$_predictPath");

      final response = await http
          .post(
            uri,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"text": rawText}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return "AI error (${response.statusCode})";
      }

      final data = jsonDecode(response.body);

      // Expected formats:
      // 1) {"label":"Positive","scores":[...]}
      // 2) {"prediction":"Positive","probabilities":[...]}
      // 3) {"class_index":3,"scores":[...]}
      final label = (data["label"] ?? data["prediction"])?.toString();
      if (label != null && label.isNotEmpty) return label; // returning labels

      final classIndex = data["class_index"];
      if (classIndex is int && classIndex >= 0 && classIndex < _labels.length) {
        return _labels[classIndex];
      }

      return "Unknown";
    } catch (e) {
      return "AI offline";
    }
  }

  void close() {
  }
}

