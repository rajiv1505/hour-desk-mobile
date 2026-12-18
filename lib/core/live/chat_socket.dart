import 'dart:async';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../network/api_client.dart';

class ChatEvent {
  const ChatEvent(this.name, this.data);
  final String name;
  final dynamic data;
}

/// The live connection to the chat server (socket.io on `/api/v1/chat-socket`). New messages, read marks, membership
/// and presence changes arrive here; sending and reading still go through the REST API.
class ChatSocket {
  ChatSocket._();
  static final ChatSocket instance = ChatSocket._();

  static const _events = ['chat:message', 'chat:read', 'chat:conversation', 'chat:removed', 'chat:presence'];

  final connected = false.obs;
  final _stream = StreamController<ChatEvent>.broadcast();
  Stream<ChatEvent> get events => _stream.stream;

  io.Socket? _socket;
  bool _wanted = false;
  bool _connecting = false;
  Timer? _retry;

  Future<void> connect() async {
    _wanted = true;
    if (_connecting || (_socket?.connected ?? false)) return;
    _connecting = true;
    try {
      final token = await ApiClient.instance.validAccessToken();
      if (token == null || !_wanted) return;
      _socket?.dispose();
      final s = io.io(
        AppConfig.baseUrl,
        io.OptionBuilder()
            .setPath(AppConfig.socketPath)
            .setTransports(['websocket', 'polling'])
            .setAuth({'token': token})
            .enableForceNew()
            .enableReconnection()
            .disableAutoConnect()
            .build(),
      );
      s.onConnect((_) => connected.value = true);
      s.onDisconnect((_) => connected.value = false);
      // The token was refused (it ended while offline): get a new one and connect again.
      s.on('chat:unauthorized', (_) => _reconnectSoon());
      for (final name in _events) {
        s.on(name, (data) => _stream.add(ChatEvent(name, data)));
      }
      _socket = s;
      s.connect();
    } finally {
      _connecting = false;
    }
  }

  void _reconnectSoon() {
    connected.value = false;
    _socket?.dispose();
    _socket = null;
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), () async {
      await ApiClient.instance.refreshSession();
      if (_wanted) await connect();
    });
  }

  /// After the app comes back to the front: reconnect if the connection was lost.
  Future<void> ensureConnected() async {
    if (_wanted && !(_socket?.connected ?? false)) await connect();
  }

  void disconnect() {
    _wanted = false;
    _retry?.cancel();
    _socket?.dispose();
    _socket = null;
    connected.value = false;
  }
}
