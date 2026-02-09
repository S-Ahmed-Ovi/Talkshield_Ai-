import 'package:web_socket_channel/web_socket_channel.dart';

class WsService {
  late WebSocketChannel channel;

  void connect(String url) {
    channel = WebSocketChannel.connect(Uri.parse(url));
  }

  void send(String msg) {
    channel.sink.add(msg);
  }

  void close() {
    channel.sink.close();
  }
}
