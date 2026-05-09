import 'dart:developer';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../core/api/endpoints.dart';
import '../../core/storage/token_storage.dart';
import '../../infrastructure/controller/auth_controller/auth_controller.dart';

class OrderSocketService extends GetxService {
  IO.Socket? _socket;
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();
  String? _userId;

  // Callbacks for Passenger
  Function(String driverId)? onDriverAccepted;
  Function(String status)? onStatusUpdated;
  Function(double amount)? onOrderCompleted;
  Function()? onOrderCancelled;

  // Callbacks for Driver
  Function(Map<String, dynamic> data)? onNewOrderRequest;

  // Callbacks for Chat
  Function(Map<String, dynamic> data)? onChatMessage;

  Future<void> init({String? userId}) async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null) {
      log('⚠️ OrderSocketService: Token topilmadi, ulanish bekor qilindi');
      return;
    }
    
    if (userId != null) _userId = userId;

    log('🔗 Order WebSocket ulanmoqda: ${Endpoints.wsUrl}');

    _socket = IO.io(
      Endpoints.wsUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .setPath('/ws') // Backend /ws path'ni ishlatsa
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    _socket!.onConnect((_) {
      log('✅ Order WebSocket muvaffaqiyatli ulandi');
      if (_userId != null) {
        register(_userId!);
      }
    });

    _socket!.onConnectError((err) => log('❌ Order WebSocket ulanishda xatolik: $err'));
    _socket!.onError((err) => log('❌ Order WebSocket xatosi: $err'));

    _socket!.onDisconnect((reason) {
      log('❌ Order WebSocket uzildi: $reason');
    });

    // --- Passenger Listeners ---
    _socket!.on('order:accepted', (data) {
      log('📥 Order accepted: $data');
      onDriverAccepted?.call(data['driver_id']);
    });

    _socket!.on('order:status_updated', (data) {
      log('📥 Status updated: $data');
      onStatusUpdated?.call(data['status']);
    });

    _socket!.on('order:completed', (data) {
      log('📥 Order completed: $data');
      onOrderCompleted?.call((data['amount'] as num).toDouble());
    });

    _socket!.on('order:cancelled', (_) {
      log('📥 Order cancelled');
      onOrderCancelled?.call();
    });

    // --- Driver Listeners ---
    _socket!.on('order:request', (data) {
      log('🔔 YANGI BUYURTMA KELDI: $data');
      onNewOrderRequest?.call(data);
    });

    // --- Chat Listeners ---
    _socket!.on('chat:message', (data) {
      onChatMessage?.call(data);
    });
  }

  void register(String userId) {
    _userId = userId;
    if (_socket != null && _socket!.connected) {
      _socket?.emit('register', {'userId': userId});
      log('📤 User ro\'yxatdan o\'tkazildi: $userId');
    } else {
      log('⚠️ Socket ulanmagan, register kechiktirildi');
    }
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
    _userId = null;
    log('🔌 Order WebSocket yopildi');
  }

  bool get isConnected => _socket?.connected ?? false;
}
