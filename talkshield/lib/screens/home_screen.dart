import 'package:flutter/material.dart';
import 'check_message.dart';
import 'settings_screen.dart';
import '../widgets/chatbot_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TalkShield"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              child: const Text("Check SMS"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CheckMessageScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            const ChatbotWidget(),
          ],
        ),
      ),
    );
  }
}
