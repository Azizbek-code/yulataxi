import 'dart:developer';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../core/api/endpoints.dart';
import '../../core/storage/token_storage.dart';

class OrderSocketService extends GetxService {
  IO.Socket? _socket;
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  // Callbacks for Passenger
  Function(String driverId)? onDriverAccepted;
  Function(String status)? onStatusUpdated;
  Function(double amount)? onOrderCompleted;
  Function()? onOrderCancelled;

  // Callbacks for Driver
  Function(Map<String, dynamic> data)? onNewOrderRequest;

  // Callbacks for Chat
  Function(Map<String, dynamic> data)? onChatMessage;

  Future<void> init() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null) return;

    _socket = IO.io(
      '${Endpoints.wsUrl}/ws',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      log('✅ Order WebSocket connected');
    });

    _socket!.onDisconnect((_) {
      log('❌ Order WebSocket disconnected');
    });

    // --- Passenger Listeners ---
    _socket!.on('order:accepted', (data) {
      onDriverAccepted?.call(data['driver_id']);
    });

    _socket!.on('order:status_updated', (data) {
      onStatusUpdated?.call(data['status']);
    });

    _socket!.on('order:completed', (data) {
      onOrderCompleted?.call((data['amount'] as num).toDouble());
    });

    _socket!.on('order:cancelled', (_) {
      onOrderCancelled?.call();
    });

    // --- Driver Listeners ---
    _socket!.on('order:request', (data) {
      onNewOrderRequest?.call(data);
    });

    // --- Chat Listeners ---
    _socket!.on('chat:message', (data) {
      onChatMessage?.call(data);
    });

    _socket!.connect();
  }

  void register(String userId) {
    _socket?.emit('register', {'userId': userId});
  }

  void acceptOrder(String orderId, String driverId) {
    _socket?.emit('order:accept', {'orderId': orderId, 'driverId': driverId});
  }

  void sendMessage(String chatId, String message) {
    _socket?.emit('chat:send', {'chatId': chatId, 'message': message});
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  bool get isConnected => _socket?.connected ?? false;
}
