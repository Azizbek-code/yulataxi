import 'dart:developer';

import 'package:permission_handler/permission_handler.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

///  Joylashuvni olish
class LocationService {
  Future<bool> requestPermission() async {
    var status = await Permission.location.status;

    if (status.isDenied) {
      status = await Permission.location.request();
    }

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }

  Future<Position?> getCurrentLocation() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) return null;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return await getCurrentLocation();
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );
    } catch (e) {
      log("❌ LocationService Error: $e");
      return null;
    }
  }

  /// So‘nggi joylashuv
  Future<Position?> getLastKnownLocation() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      log("⚠️ getLastKnownLocation error: $e");
      return null;
    }
  }

  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    );
  }
}

class LocationSocketService {
  IO.Socket? _socket;

  Future<void> connect() async {
    try {
      log("🔗 Socket.io ulanmoqda...");

      _socket = IO.io(
        'wss://yulla.uz',
        IO.OptionBuilder()
            .setTransports(['websocket']) // Faqat WebSocket orqali
            .disableAutoConnect()
            .setPath('/ws/location/') // agar backendda path mavjud bo‘lsa
            .build(),
      );

      _socket!.connect();

      _socket!.onConnect((_) {
        log('✅ Socket ulandi');
      });

      _socket!.onDisconnect((_) {
        log('⚠️ Socket uzildi');
      });

      _socket!.onError((err) {
        log('❌ Socket xatolik: $err');
      });

      _socket!.on('connect_error', (err) {
        log('🚫 Connect error: $err');
      });
    } catch (e) {
      log('❌ Exception: $e');
    }
  }

  void sendLocation(LocationModel model, {bool isDriver = false}) {
    if (_socket == null || !_socket!.connected) {
      log('⚠️ Socket ulanmagan — yuborilmadi');
      return;
    }

    final event = isDriver
        ? 'location:driver-update'
        : 'location:passenger-update';
    final data = isDriver ? model.toJsonDriver() : model.toJson();

    _socket!.emit(event, data);
    log('📤 Joylashuv yuborildi: $data');
  }

  void close() {
    _socket?.disconnect();
    _socket?.dispose();
    log('🔌 Socket yopildi');
  }
}
