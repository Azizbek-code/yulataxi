import 'package:yula/core/all_file_path/all_file_path.dart';

import 'dart:developer';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class LocationSocketController extends GetxController {
  IO.Socket? socket;
  StreamSubscription<Position>? _positionStream;

  Future<void> createOrder() async {
    final dio = Dio();
    final url = "${AppAndpoint.baseUrl}${AppAndpoint.taxiOrderCreate}";
    log("URL for web socket $url");
    try {
      final response = await dio.post(
        url,
        options: Options(
          headers: {
            "Authorization": "Bearer TOKENING_BU_YERDA",
            "Content-Type": "application/json",
          },
        ),
        data: {
          "start_lat": 41.311081,
          "start_lng": 69.240562,
          "end_lat": 41.327,
          "end_lng": 69.281,
          "taxiCategoryId": "eco",
          "payment_method": "card",
        },
      );

      print("✅ Order yaratildi: ${response.data}");
    } catch (e) {
      print("❌ Order yaratishda xato: $e");
    }
  }

  String? orderId;
  String? userId;
  String? driverId;
  bool isDriver = false;

  final RxMap<String, dynamic> latestEvent = <String, dynamic>{}.obs;
  
  // 📍 Driver va User joylashuvlari
  final Rx<Position?> driverLocation = Rx<Position?>(null);
  final Rx<Position?> userLocation = Rx<Position?>(null);
  
  // 📏 Masofa (metrda)
  final RxDouble distanceToDriver = double.infinity.obs;
  
  // 🎯 Destination (manzil) joylashuvi
  final Rx<Position?> destinationLocation = Rx<Position?>(null);
  final RxDouble distanceToDestination = double.infinity.obs;
  
  // 🚗 Order holati
  final RxBool hasActiveOrder = false.obs;

  /// 📏 Driver va User orasidagi masofani hisoblash
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
  
  /// 🎯 Destination (manzil) joylashuvini o'rnatish
  void setDestination(double lat, double lng) {
    destinationLocation.value = Position(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
    hasActiveOrder.value = true;
    log("🎯 Destination o'rnatildi: $lat, $lng");
  }
  
  /// 🧹 Destination va order holatini tozalash
  void clearDestination() {
    destinationLocation.value = null;
    distanceToDestination.value = double.infinity;
    hasActiveOrder.value = false;
    log("🧹 Destination tozalandi");
  }

  /// 🔌 WebSocket ulanish
  Future<void> connectWebSocket({
    required String orderId,
    required String userId,
    required String driverId,
    required bool isDriver,
  }) async {
    try {
      this.orderId = orderId;
      this.userId = userId;
      this.driverId = driverId;
      this.isDriver = isDriver;

      log("🔗 Socket.io ulanmoqda...");
      log("   Order ID: $orderId");
      log("   User ID: $userId");
      log("   Driver ID: $driverId");
      log("   Is Driver: $isDriver");

      // 🎯 Environment'dan WebSocket URL'ni olish
      final baseUrl = Environment.wsBaseUrl.replaceAll('ws://', 'http://').replaceAll('wss://', 'https://');

      // 🎯 Socket.io ulanishda query parameters yuborish
      socket = IO.io(
        "$baseUrl/chat",
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setQuery({
              'orderId': orderId,
              'userId': userId,
              'driverId': driverId,
              'isDriver': isDriver.toString(),
            })
            .build(),
      );

      socket!.onConnect((_) {
        log("✅ Socket ulandi: ${socket!.id}");
        
        // 🔹 Socket ulangandan keyin ma'lumotlarni emit qilamiz
        socket!.emit('join-order', {
          'orderId': orderId,
          'userId': userId,
          'driverId': driverId,
          'isDriver': isDriver,
        });
        log("📤 join-order emit qilindi");
        
        startSendingLocation();
        listenToSocket();
      });

      socket!.onDisconnect((reason) {
        log("⚠️ Socket yopildi. Sabab: $reason");
        stopSendingLocation();
      });
      
      socket!.onConnectError((err) {
        log("🚫 Connect error: $err");
      });
      
      socket!.onError((err) {
        log("❌ Socket xatolik: $err");
      });
    } catch (e) {
      log("❌ WebSocket ulanishda xato: $e");
    }
  }

  /// 📤 Joylashuv yuborishni boshlash
  void startSendingLocation() {
    _positionStream?.cancel();

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 3,
          ),
        ).listen((pos) {
          // 📍 User joylashuvini yangilaymiz (agar user bo'lsa)
          if (!isDriver) {
            userLocation.value = pos;
          } else {
            // 📍 Driver joylashuvini yangilaymiz
            driverLocation.value = pos;
            
            // 🎯 Driver bo'lsa va destination mavjud bo'lsa, masofani hisoblaymiz
            if (destinationLocation.value != null) {
              distanceToDestination.value = _calculateDistance(
                pos.latitude,
                pos.longitude,
                destinationLocation.value!.latitude,
                destinationLocation.value!.longitude,
              );
              log("📏 Manzilgacha masofa: ${distanceToDestination.value.toStringAsFixed(1)} m");
            }
          }
          
          final model = LocationModel(
            lat: pos.latitude,
            lng: pos.longitude,
            accuracy: pos.accuracy,
            speed: pos.speed * 3.6,
            bearing: pos.heading,
            orderId: orderId,
            userId: isDriver ? null : userId,
            driverId: isDriver ? driverId : null,
          );

          try {
            socket?.emit(
              isDriver ? "location:driver-update" : "location:passenger-update",
              model.toJson(),
            );
            log("📤 Joylashuv yuborildi: ${pos.latitude}, ${pos.longitude}");
          } catch (e) {
            log("❌ Yuborishda xato: $e");
          }
        });

    log("▶️ Real-time joylashuv yuborish boshlandi");
  }

  /// 👂 Socketni tinglash
  void listenToSocket() {
    // 🎯 Order qabul qilindi (driver uchun)
    socket?.on("order:accepted", (data) {
      log("✅ Order qabul qilindi: $data");
      
      if (isDriver && data is Map) {
        // Destination koordinatalarini olish
        final endLat = data['end_lat'] ?? data['endLat'];
        final endLng = data['end_lng'] ?? data['endLng'];
        
        if (endLat != null && endLng != null) {
          final lat = (endLat is num) ? endLat.toDouble() : double.parse(endLat.toString());
          final lng = (endLng is num) ? endLng.toDouble() : double.parse(endLng.toString());
          
          setDestination(lat, lng);
          log("🎯 Order destination o'rnatildi: $lat, $lng");
        }
      }
    });
    
    // 📥 Haydovchi joylashuvi
    socket?.on("location:driver-update", (data) {
      log("📥 Haydovchi joylashuvi keldi: $data");
      latestEvent.assignAll(data);
      
      // 📍 Driver locationni saqlaymiz (faqat user bo'lsa)
      if (!isDriver && data is Map) {
        final lat = data['lat'] ?? data['latitude'];
        final lng = data['lng'] ?? data['longitude'];
        
        if (lat != null && lng != null) {
          // Driver locationni Position object sifatida saqlaymiz
          driverLocation.value = Position(
            latitude: (lat is num) ? lat.toDouble() : double.parse(lat.toString()),
            longitude: (lng is num) ? lng.toDouble() : double.parse(lng.toString()),
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            altitudeAccuracy: 0,
            heading: 0,
            headingAccuracy: 0,
            speed: 0,
            speedAccuracy: 0,
          );
          
          // 📏 Masofani hisoblaymiz
          if (userLocation.value != null) {
            distanceToDriver.value = _calculateDistance(
              userLocation.value!.latitude,
              userLocation.value!.longitude,
              driverLocation.value!.latitude,
              driverLocation.value!.longitude,
            );
            log("📏 Masofa: ${distanceToDriver.value.toStringAsFixed(1)} metr");
          }
        }
      }
    });

    // 📥 Yo'lovchi joylashuvi
    socket?.on("location:passenger-update", (data) {
      log("📥 Yo'lovchi joylashuvi keldi: $data");
      latestEvent.assignAll(data);
    });

    // ✅ Buyurtma yakunlandi
    socket?.on("order:completed", (data) {
      log("✅ Buyurtma yakunlandi: $data");
      
      // Destination va order holatini tozalash
      if (isDriver) {
        clearDestination();
      }
    });

    // 🔔 Server'dan disconnect xabari
    socket?.on("disconnect", (reason) {
      log("🔴 Server socket'ni yopdi. Sabab: $reason");
    });

    // ⚠️ Xato xabarlari
    socket?.on("error", (data) {
      log("❌ Server xatosi: $data");
    });

    // 🔗 Reconnect eventlari
    socket?.on("reconnect", (attemptNumber) {
      log("🔄 Socket qayta ulandi. Urinish: $attemptNumber");
      // Qayta ulanganda join-order emit qilamiz
      socket?.emit('join-order', {
        'orderId': orderId,
        'userId': userId,
        'driverId': driverId,
        'isDriver': isDriver,
      });
    });

    socket?.on("reconnect_attempt", (attemptNumber) {
      log("🔄 Qayta ulanishga harakat: $attemptNumber");
    });

    socket?.on("reconnect_error", (error) {
      log("❌ Qayta ulanish xatosi: $error");
    });

    socket?.on("reconnect_failed", (_) {
      log("❌ Qayta ulanish muvaffaqiyatsiz");
    });
  }

  /// ⏹ Joylashuv yuborishni to‘xtatish
  void stopSendingLocation() {
    _positionStream?.cancel();
    log("⏹ Joylashuv yuborish to‘xtatildi");
  }

  void disconnectWebSocket() {
    try {
      // 🔹 Joylashuv streamni to‘xtatamiz
      _positionStream?.cancel();
      _positionStream = null;
      log("⏹ Joylashuv stream to‘xtatildi");
      if (socket != null && socket!.connected) {
        socket!.disconnect();
        socket!.close();
        socket!.dispose();
        socket = null;
        log('🔌 Socket.io ulanishi uzildi.');
      } else {
        log("Socket yopilmadi");
      }
    } catch (e) {
      log("⚠️ Socket yopishda xato: $e");
    }
  }

  @override
  void onClose() {
    disconnectWebSocket();
    super.onClose();
  }
}
