import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;

class ApiService {
  // Auto-select backend base URL depending on runtime environment.
  // - On Android emulator use 10.0.2.2 to reach host machine localhost
  // - On iOS simulator or web use 127.0.0.1
  // - For a real device, set an environment variable or replace with your LAN IP
  static String? _overrideBaseUrl;
  static String? _cachedBaseUrl;

  // Call this from tests or debug UI to force a specific backend URL (e.g. http://192.168.1.42:8000)
  static void setOverrideBaseUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      _overrideBaseUrl = null;
    } else {
      _overrideBaseUrl = trimmed;
    }
    _cachedBaseUrl = null;
  }

  static Future<String> _discoverBaseUrl() async {
    if (_overrideBaseUrl != null) {
      // if an override is set, verify it's reachable quickly
      try {
        final uri = Uri.parse('${_overrideBaseUrl!}/');
        final resp = await http.get(uri).timeout(const Duration(seconds: 2));
        if (resp.statusCode >= 200 && resp.statusCode < 500) {
          _cachedBaseUrl = _overrideBaseUrl;
          return _overrideBaseUrl!;
        }
      } catch (_) {
        // fallthrough to discovery
      }
    }
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;

    final candidates = <String>[];
    if (Platform.isAndroid) {
      // Common Android emulator/localhost mappings
      candidates.addAll([
        'http://10.0.2.2:8000',
        'http://127.0.0.1:8000',
        'http://localhost:8000',
      ]);
    } else {
      candidates.addAll(['http://127.0.0.1:8000', 'http://localhost:8000']);
    }

    for (final base in candidates) {
      try {
        final uri = Uri.parse('$base/');
        final resp = await http.get(uri).timeout(const Duration(seconds: 2));
        if (resp.statusCode >= 200 && resp.statusCode < 500) {
          _cachedBaseUrl = base;
          return base;
        }
      } catch (_) {
        // try next
      }
    }

    throw Exception('Could not reach backend on common addresses.\n'
        'If you are running on an Android emulator the app should use 10.0.2.2:8000.\n'
        'If you are running on a physical device either: (1) run `adb reverse tcp:8000 tcp:8000` from your dev machine,\n'
        '(2) use your dev machine LAN IP and call `ApiService.setOverrideBaseUrl("http://192.168.x.y:8000")`,\n'
        'or (3) expose the backend via ngrok.');
  }

  static Future<Map<String, dynamic>> checkMessage(String message) async {
    final base = await _discoverBaseUrl();
    final url = Uri.parse('$base/api/check');

    final response = await http
        .post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "message": message,
      }),
    )
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Backend error: ${response.statusCode} ${response.body}");
    }
  }

  // Chat endpoint used by ChatbotScreen. Returns the bot reply as a string.
  static Future<String> chat(String message) async {
    final base = await _discoverBaseUrl();
    final url = Uri.parse('$base/api/chat');

    try {
      final response = await http
          .post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"message": message}),
      )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return (body['reply'] ?? body['response'] ?? body['message'] ?? jsonEncode(body)).toString();
      } else {
        return 'Backend error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
}
