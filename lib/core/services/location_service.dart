import 'dart:async';
import 'dart:developer';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:yula/infrastructure/models/location/location_model.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';

class LocationService {
  final _apiClient = ApiClient();
  IO.Socket? _socket;
  String? _orderId;
  StreamSubscription<Position>? _positionSubscription;

  void setSocket(IO.Socket socket) {
    _socket = socket;
  }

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

  Future<void> startTracking({
    required String orderId,
    required String driverId,
  }) async {
    _orderId = orderId;

    // Permission so'rash
    await requestPermission();

    // To'xtatish agar oldinroq boshlangan bo'lsa
    await stopTracking();

    // Real-time stream
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // 10 metr o'zgarganda
      ),
    ).listen((Position position) async {
      // WebSocket orqali real-time yuborish
      if (_socket != null && _socket!.connected) {
        _socket!.emit('location:driver-update', {
          'lat': position.latitude,
          'lng': position.longitude,
          'speed': position.speed,
          'bearing': position.heading,
          'orderId': _orderId,
        });
      }

      // HTTP orqali database ga saqlash (har 10 sekundda)
      await _saveLocationToDatabase(
        driverId: driverId,
        lat: position.latitude,
        lng: position.longitude,
        speed: position.speed,
        bearing: position.heading,
      );
    });
  }

  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _orderId = null;
    log('📍 Tracking to‘xtatildi');
  }

  Future<void> _saveLocationToDatabase({
    required String driverId,
    required double lat,
    required double lng,
    required double speed,
    required double bearing,
  }) async {
    try {
      await _apiClient.post(
        Endpoints.saveDriverLocation,
        data: {
          'driverId': driverId,
          'orderId': _orderId,
          'lat': lat,
          'lng': lng,
          'speed': speed,
          'bearing': bearing,
        },
      );
    } catch (e) {
      log('Lokatsiya saqlash xatosi: $e');
    }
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
