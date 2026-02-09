import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _saving = false;
  static const MethodChannel _roleChannel = MethodChannel('talkshield/default_sms');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString('backend_override');
    if (url != null) _urlController.text = url;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    final val = _urlController.text.trim();
    if (val.isEmpty) {
      await prefs.remove('backend_override');
      ApiService.setOverrideBaseUrl('');
    } else {
      await prefs.setString('backend_override', val);
      ApiService.setOverrideBaseUrl(val);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _requestDefaultSmsRole() async {
    try {
      await _roleChannel.invokeMethod('requestDefaultSmsRole');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Backend override URL (for device testing)'),
            const SizedBox(height: 8),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(hintText: 'http://192.168.1.42:8000'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving ? const CircularProgressIndicator() : const Text('Save'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _requestDefaultSmsRole,
                  child: const Text('Request Default SMS Role'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
