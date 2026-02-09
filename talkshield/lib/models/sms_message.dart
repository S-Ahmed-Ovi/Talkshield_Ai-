// lib/models/sms_message.dart
class SMSMessageModel {
  final String id;
  final String address;
  final String body;
  final int dateMillis;
  final String label; // 'legit', 'spam', 'fraud', etc.

  SMSMessageModel({
    required this.id,
    required this.address,
    required this.body,
    required this.dateMillis,
    required this.label,
  });
}
