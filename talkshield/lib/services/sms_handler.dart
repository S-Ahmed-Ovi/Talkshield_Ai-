import 'dart:async';
import '../db/message_db.dart';
import 'api_service.dart';
import 'notification_service.dart';
import 'package:flutter/services.dart';

class SmsHandler {
  static const EventChannel _channel = EventChannel('talkshield/sms_stream');
  StreamSubscription? _sub;

  // Very small local heuristic for offline classification fallback.
  // Returns map { 'label': 'spam'|'safe', 'confidence': double }
  Map<String, dynamic> _localHeuristic(String text) {
    final t = text.toLowerCase();
    final spamIndicators = [
      'http://',
      'https://',
      'www.',
      'free',
      'win',
      'prize',
      'congrat',
      'congrats',
      'urgent',
      'call now',
      'claim'
    ];
    var score = 0.0;
    for (final kw in spamIndicators) {
      if (t.contains(kw)) score += 1.0;
    }
    if (score <= 0) return {'label': 'safe', 'confidence': 0.9};
    // Normalize confidence between 0.5 and 0.95
    final confidence = (0.5 + (score / (spamIndicators.length)) * 0.45).clamp(0.5, 0.95);
    return {'label': 'spam', 'confidence': confidence};
  }

  void start() {
    // initialize notifications
    NotificationService.init();

    // On start, try to fetch existing SMS from the system provider and process them
    final MethodChannel roleChannel = MethodChannel('talkshield/default_sms');
    roleChannel.invokeMethod('getAllSms').then((value) async {
      try {
        final list = value as List<dynamic>;
        for (final item in list) {
          final map = Map<String, dynamic>.from(item as Map);
          final address = (map['address'] ?? 'unknown') as String;
          final body = (map['body'] ?? '') as String;
          final timestamp = (map['date'] ?? DateTime.now().millisecondsSinceEpoch) as int;
          final exists = await MessageDb.exists(address, body, timestamp);
          if (!exists) {
            final msg = Message(address: address, body: body, timestamp: timestamp);
            final id = await MessageDb.insert(msg);
            // try backend, otherwise fallback locally
            try {
              final res = await ApiService.checkMessage(body);
              final spam = res['spam'] as Map?;
              String label = res['final_verdict'] ?? (spam != null && spam['label'] == 'spam' ? 'spam' : 'safe');
              double confidence = 0.0;
              if (spam != null && spam['confidence'] != null) {
                confidence = (spam['confidence'] as num).toDouble();
              }
              await MessageDb.updateLabel(id, label, confidence);
            } catch (_) {
              final fb = _localHeuristic(body);
              await MessageDb.updateLabel(id, fb['label'] as String, fb['confidence'] as double);
            }
          }
        }
      } catch (_) {}
    }).catchError((_) {
      // ignore if method not available or permission denied
    });

    _sub = _channel.receiveBroadcastStream().listen((event) async {
      try {
        // event expected to be a map with address/body
        final map = Map<String, dynamic>.from(event as Map);
        final address = (map['address'] ?? 'unknown') as String;
        final body = (map['body'] ?? '') as String;
        final timestamp = DateTime.now().millisecondsSinceEpoch;

        final msg = Message(address: address, body: body, timestamp: timestamp);
        final id = await MessageDb.insert(msg);

        // call backend to check message; if backend fails, fall back to local heuristic
        String label = 'unknown';
        double confidence = 0.0;
        try {
          final res = await ApiService.checkMessage(body);
          final spam = res['spam'] as Map?;
          label = res['final_verdict'] ?? (spam != null && spam['label'] == 'spam' ? 'spam' : 'safe');
          if (spam != null && spam['confidence'] != null) {
            confidence = (spam['confidence'] as num).toDouble();
          }
        } catch (e) {
          // backend not reachable or error — use lightweight local heuristic
          final fallback = _localHeuristic(body);
          label = fallback['label'] as String;
          confidence = (fallback['confidence'] as double);
        }
        await MessageDb.updateLabel(id, label, confidence);
        // Attempt to insert into system provider if we are the default SMS app
        try {
          final MethodChannel roleChannel = MethodChannel('talkshield/default_sms');
          await roleChannel.invokeMethod('insertSms', {
            'address': address,
            'body': body,
            'date': timestamp,
          });
        } catch (_) {
          // ignore if not default or insertion failed
        }

        // show a notification when a new message has been inserted (will be updated when label changes)
        NotificationService.showMessageLabel('New message', '$address: ${body.length > 80 ? '${body.substring(0, 80)}...' : body}');
      } catch (_) {
        // ignore parse errors
      }
    });
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }
}
