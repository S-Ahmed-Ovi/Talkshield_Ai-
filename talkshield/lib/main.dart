import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/home_screen.dart';
import 'services/sms_handler.dart';
import 'services/notification_service.dart';
import 'package:flutter/scheduler.dart';

void main() {
  runApp(const TalkShieldApp());
}

class TalkShieldApp extends StatefulWidget {
  const TalkShieldApp({super.key});

  @override
  State<TalkShieldApp> createState() => _TalkShieldAppState();
}

class _TalkShieldAppState extends State<TalkShieldApp> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
    // Start SMS native event listening
    final handler = SmsHandler();
    handler.start();
    // initialize local notifications
    // ignore: unawaited_futures
    NotificationService.init();
  }

  Future<void> _requestPermissions() async {
    // Request SMS permissions used by the app. Adjust as needed.
    final status = await Permission.sms.request();
    if (status.isPermanentlyDenied) {
      // Show a dialog directing the user to app settings.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _showPermissionDialog();
      });
    }
    // Storage permission may be needed for attachments or DB exports.
    await Permission.storage.request();
  }

  void _showPermissionDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissions required'),
        content: const Text('SMS permission was permanently denied. Open app settings to enable it.'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TalkShield',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
