import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../db/message_db.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late Future<List<Message>> _messages;
  StreamSubscription<Message>? _updatesSub;

  @override
  void initState() {
    super.initState();
    _load();
    _updatesSub = MessageDb.updates.listen((m) {
      if (!mounted) return;
      // show a brief notification when a message label is updated
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message labeled ${m.label} — ${m.address}')),
      );
      setState(() => _load());
    });
  }

  @override
  void dispose() {
    _updatesSub?.cancel();
    super.dispose();
  }

  void _load() {
    _messages = MessageDb.getAll();
  }

  // Method channel to request default SMS role from native Android
  static const MethodChannel _roleChannel = MethodChannel('talkshield/default_sms');

  Future<void> _requestDefaultSmsRole() async {
    try {
      await _roleChannel.invokeMethod('requestDefaultSmsRole');
    } catch (_) {
      // ignore
    }
  }

  void _showMarkDialog(Message m) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Label message'),
        content: Text('Mark message from ${m.address} as:'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await MessageDb.updateLabel(m.id!, 'spam', 1.0);
              setState(() => _load());
            },
            child: const Text('Spam'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await MessageDb.updateLabel(m.id!, 'safe', 1.0);
              setState(() => _load());
            },
            child: const Text('Safe'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inbox'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() => _load()),
            ),
            IconButton(
              icon: const Icon(Icons.assignment_ind),
              tooltip: 'Request Default SMS App',
              onPressed: _requestDefaultSmsRole,
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'All'), Tab(text: 'Inbox'), Tab(text: 'Spam')]),
        ),
        body: TabBarView(children: [
          // All
          FutureBuilder<List<Message>>(
        future: _messages,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.isEmpty) return const Center(child: Text('No messages'));
              final msgs = snap.data!;
              return ListView.separated(
                itemCount: msgs.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  return ListTile(
                    title: Text(m.address),
                    subtitle: Text(m.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(m.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${(m.confidence * 100).toStringAsFixed(0)}%')
                      ],
                    ),
                    onLongPress: () => _showMarkDialog(m),
                  );
                },
              );
        },
          ),

          // Inbox (label != spam)
          FutureBuilder<List<Message>>(
            future: _messages,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              final msgs = (snap.data ?? []).where((m) => m.label != 'spam').toList();
              if (msgs.isEmpty) return const Center(child: Text('No inbox messages'));
              return ListView.separated(
                itemCount: msgs.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  return ListTile(
                    title: Text(m.address),
                    subtitle: Text(m.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Text(m.label),
                    onLongPress: () => _showMarkDialog(m),
                  );
                },
              );
            },
          ),

          // Spam
          FutureBuilder<List<Message>>(
            future: _messages,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              final msgs = (snap.data ?? []).where((m) => m.label == 'spam').toList();
              if (msgs.isEmpty) return const Center(child: Text('No spam messages'));
              return ListView.separated(
                itemCount: msgs.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  return ListTile(
                    title: Text(m.address),
                    subtitle: Text(m.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Text(m.label),
                    onLongPress: () => _showMarkDialog(m),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }
}