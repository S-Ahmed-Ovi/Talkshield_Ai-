import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CheckMessageScreen extends StatefulWidget {
  const CheckMessageScreen({super.key});

  @override
  State<CheckMessageScreen> createState() => _CheckMessageScreenState();
}

class _CheckMessageScreenState extends State<CheckMessageScreen> {
  final TextEditingController controller = TextEditingController();
  String result = "";
  bool loading = false;

  Future<void> checkMessage() async {
    if (controller.text.isEmpty) return;

    if (!mounted) return;
    setState(() {
      loading = true;
      result = "";
    });

    try {
      final response = await ApiService.checkMessage(controller.text);

      if (!mounted) return;
      setState(() {
        result = """
Spam: ${response['spam']['label']}
Fraud: ${response['fraud']['label']}
Final Verdict: ${response['final_verdict']}
""";
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          result = "Error: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Check Message")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Paste SMS message here",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : checkMessage,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Check"),
            ),
            const SizedBox(height: 20),
            Text(
              result,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
