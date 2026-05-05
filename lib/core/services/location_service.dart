import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../api/api_client.dart';
import '../api/endpoints.dart';

class LocationService {
  final _apiClient = ApiClient();
  IO.Socket? _socket;
  String? _orderId;

  void setSocket(IO.Socket socket) {
    _socket = socket;
  }

  Future<void> startTracking({
    required String orderId,
    required String driverId,
  }) async {
    _orderId = orderId;

    // Permission so'rash
    await _requestLocationPermission();

    // Real-time stream
    Geolocator.getPositionStream(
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
      print('Lokatsiya saqlash xatosi: $e');
    }
  }

  Future<void> _requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Lokatsiya ruxsati berilmadi');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Lokatsiya ruxsati butunlay rad etilgan');
    }
  }

  Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('GetCurrentLocation error: $e');
      return null;
    }
  }
}
