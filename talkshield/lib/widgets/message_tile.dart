import 'package:flutter/material.dart';

class MessageTile extends StatelessWidget {
  final String address;
  final String body;
  final DateTime date;

  const MessageTile({
    super.key,
    required this.address,
    required this.body,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(address, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(body),
      trailing: Text(
        "${date.hour}:${date.minute.toString().padLeft(2, '0')}",
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }
}
