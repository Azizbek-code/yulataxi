import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../api/endpoints.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  late IO.Socket socket;

  factory SocketService() => _instance;
  SocketService._internal();

  void connect(String token) {
    socket = IO.io(
      Endpoints.wsUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    socket.onConnect((_) {
      print('✅ WebSocket ulandi');
      socket.emit('join');
    });

    socket.onDisconnect((_) {
      print('❌ WebSocket uzilib ketdi');
    });

    socket.connect();
  }

  // Driver Location Event (Haydovchi joylashuvini qabul qilish)
  void onDriverLocationUpdate(Function(Map<String, dynamic>) callback) {
    socket.on('location:driver-updated', (data) {
      callback(data);
    });
  }

  // Chat Message Event
  void onMessageReceived(Function(Map<String, dynamic>) callback) {
    socket.on('chat:message', (data) {
      callback(data);
    });
  }

  // Order Status Event
  void onOrderStatusChanged(Function(Map<String, dynamic>) callback) {
    socket.on('order:status-changed', (data) {
      callback(data);
    });
  }

  void disconnect() {
    socket.disconnect();
  }

  bool get isConnected => socket.connected;
}
