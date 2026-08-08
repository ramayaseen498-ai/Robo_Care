import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/network/robot_config.dart';
import '../models/robot_event.dart';

/// Maintains a WebSocket connection to the Raspberry Pi and emits
/// live [RobotEvent]s. Used by [HttpRobotApiService].
class RobotWebSocketService {
  RobotWebSocketService({required this.config});

  final RobotConfig config;

  final StreamController<RobotEvent> _controller =
      StreamController<RobotEvent>.broadcast();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  bool _connected = false;

  Stream<RobotEvent> get events => _controller.stream;

  bool get isConnected => _connected;

  Future<void> connect() async {
    await disconnect();
    _channel = WebSocketChannel.connect(Uri.parse(config.wsUrl));
    _subscription = _channel!.stream.listen(
      (message) {
        if (message is! String) return;
        try {
          final decoded = jsonDecode(message);
          if (decoded is Map<String, dynamic>) {
            _controller.add(RobotEvent.fromJson(decoded));
          }
        } on FormatException {
          // Ignore malformed frames.
        }
      },
      onDone: () => _setConnected(false),
      onError: (Object _) => _setConnected(false),
      cancelOnError: true,
    );
    _setConnected(true);
  }

  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
    _setConnected(false);
  }

  void _setConnected(bool value) {
    if (_connected == value) return;
    _connected = value;
    _controller.add(
      RobotEvent(value ? RobotEventType.connected : RobotEventType.disconnected),
    );
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
