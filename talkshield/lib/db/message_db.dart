import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:async';

class Message {
  int? id;
  String address;
  String body;
  int timestamp;
  String label;
  double confidence;

  Message({this.id, required this.address, required this.body, required this.timestamp, this.label = 'unknown', this.confidence = 0.0});

  Map<String, dynamic> toMap() {
    final map = {
      'address': address,
      'body': body,
      'timestamp': timestamp,
      'label': label,
      'confidence': confidence,
    };
    if (id != null) map['id'] = id!;
    return map;
  }

  static Message fromMap(Map<String, dynamic> m) => Message(
        id: (m['id'] as int?),
        address: (m['address'] as String?) ?? '',
        body: (m['body'] as String?) ?? '',
        timestamp: (m['timestamp'] as num?)?.toInt() ?? 0,
        label: (m['label'] as String?) ?? 'unknown',
        confidence: (m['confidence'] as num?)?.toDouble() ?? 0.0,
      );
}

class MessageDb {
  static Database? _db;
  // Broadcast stream for message updates (label changes etc.)
  static final StreamController<Message> _updatesController = StreamController<Message>.broadcast();

  static Stream<Message> get updates => _updatesController.stream;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final docs = await getApplicationDocumentsDirectory();
    final path = join(docs.path, 'talkshield_messages.db');
    return await openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE messages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          address TEXT,
          body TEXT,
          timestamp INTEGER,
          label TEXT,
          confidence REAL
        )
      ''');
    });
  }

  static Future<int> insert(Message m) async {
    final database = await db;
    return await database.insert('messages', m.toMap());
  }

  static Future<bool> exists(String address, String body, int timestamp) async {
    final database = await db;
    final rows = await database.query('messages',
        where: 'address = ? AND body = ? AND timestamp = ?', whereArgs: [address, body, timestamp], limit: 1);
    return rows.isNotEmpty;
  }

  static Future<List<Message>> getAll() async {
    final database = await db;
    final rows = await database.query('messages', orderBy: 'timestamp DESC');
    return rows.map((r) => Message.fromMap(r)).toList();
  }

  static Future<int> updateLabel(int id, String label, double confidence) async {
    final database = await db;
    final count = await database.update('messages', {'label': label, 'confidence': confidence}, where: 'id = ?', whereArgs: [id]);
    if (count > 0) {
      final rows = await database.query('messages', where: 'id = ?', whereArgs: [id]);
      if (rows.isNotEmpty) {
        final m = Message.fromMap(rows.first);
        if (!_updatesController.isClosed) _updatesController.add(m);
      }
    }
    return count;
  }
}
