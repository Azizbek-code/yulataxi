import 'dart:convert';
import 'dart:developer';
import 'dart:math' as math;
import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

// O'zingizning importlaringiz (LocationSocketService, AppColors, va h.k.)
// ... (LocationModel, LocationSocketService, AppColors, ...)

class LocationController extends GetxController {
  final Rx<Point?> userLocation = Rx<Point?>(null);
  final RxDouble speed = 0.0.obs;
  final RxDouble bearing = 0.0.obs;
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<Position>? _continuousLocationStream;

  final Rx<Point?> startPoint = Rx<Point?>(null);
  final Rx<String> startPointTitle = ''.obs;
  final Rx<Point?> endPoint = Rx<Point?>(null);
  final Rx<String> endPointTitle = ''.obs;

  final Rx<Point?> selectedLocation = Rx<Point?>(null);
  final RxList<SuggestItem> searchResults = <SuggestItem>[].obs;
  final Rx<PolylineMapObject?> routePolyline = Rx<PolylineMapObject?>(null);

  final Rx<DrivingRoute?> currentRoute = Rx<DrivingRoute?>(null);

  final RxDouble estimatedPrice = 0.0.obs;
  final RxString estimatedDistance = ''.obs;

  final RxList<Map<String, dynamic>> nearbyDrivers = <Map<String, dynamic>>[].obs;

  final RxBool isLoadingLocation = true.obs;
  final RxBool isSearching = false.obs;
  final RxBool isLoadingRoute = false.obs;

  YandexMapController? mapController;

  final RxBool isCameraFollowing = true.obs;

  late final LocationSocketService _socketService;

  String? orderId;
  String? userId;
  String? driverId;
  bool isDriver = false;

  IOWebSocketChannel? _channel;
  Timer? _locationTimer;

  @override
  void onInit() {
    super.onInit();
    _socketService = LocationSocketService();
    Future.microtask(() => initLocation());
  }

  Future<void> initLocation() async {
    try {
      isLoadingLocation.value = true;

      bool serviceEnabled = await _waitForLocationServiceEnabled();
      log("📍 Location service: $serviceEnabled");

      if (!serviceEnabled) {
        Get.snackbar(
          "Joylashuv o'chirilgan",
          "Iltimos, joylashuvni yoqing",
          backgroundColor: Colors.orange,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar("Ruxsat kerak", "Joylashuvga ruxsat berilmadi");
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        Get.snackbar("Ruxsat kerak", "Joylashuvga doimiy ruxsat kerak");
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        log("⚠️ Location timeout, using default (Tashkent)");
        return Position(
          latitude: 41.311081,
          longitude: 69.240562,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      });

      userLocation.value = Point(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      speed.value = position.speed * 3.6;
      bearing.value = position.heading;

      log('✅ Initial location: ${position.latitude}, ${position.longitude}');
      log('   Speed: ${speed.value.toStringAsFixed(1)} km/h');
      log('   Bearing: ${bearing.value.toStringAsFixed(0)}°');

      _startContinuousLocationTracking();
    } catch (e) {
      log('❌ Location error: $e');
      Get.snackbar(
        'Xatolik',
        'Joylashuvni olishda xatolik: $e',
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    } finally {
      isLoadingLocation.value = false;
    }
  }

  /// ✅ Doimo location yangilanishini kuzatish
  void _startContinuousLocationTracking() {
    _continuousLocationStream?.cancel();

    _continuousLocationStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 3, // 3 metrdan kam harakat bo'lsa yangilanmaydi
          ),
        ).listen(
          (pos) {
            final newLocation = Point(
              latitude: pos.latitude,
              longitude: pos.longitude,
            );

            userLocation.value = newLocation;
            speed.value = pos.speed * 3.6; // m/s → km/h
            bearing.value = pos.heading;

            log(
              '📍 Location updated: ${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)} | '
              'Speed: ${speed.value.toStringAsFixed(1)} km/h | '
              'Bearing: ${bearing.value.toStringAsFixed(0)}°',
            );

            // ✅ Camera'ni DOIMO yangilash (follow bo'lsa ham, bo'lmasa ham placemark harakat qiladi)
            if (mapController != null) {
              _updateCameraPosition(newLocation);
            }

            //  Serverga yuborish
            if (orderId != null && orderId!.isNotEmpty) {
              _sendLocationToServer(pos);
            }
          },
          onError: (error) {
            log('❌ Location stream error: $error');
          },
        );

    log(
      '▶️ Continuous tracking started - Camera follow: ${isCameraFollowing.value}',
    );
  }

  /// ✅ Camera'ni smooth harakat qilish
  void _updateCameraPosition(Point location) {
    if (mapController == null) return;

    try {
      // ✅ Agar camera follow yoqilgan bo'lsa - camera ham ko'chadi
      if (isCameraFollowing.value) {
        mapController!.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: location,
              zoom: 17.5, // ✅ Biroz yaqinroq
            ),
          ),
          animation: const MapAnimation(
            type: MapAnimationType.smooth,
            duration: 0.5, // ✅ 0.8 → 0.5 (tezroq animatsiya)
          ),
        );
      }
      // ✅ Agar camera follow o'chirilgan bo'lsa - faqat userLocation yangilanadi
      // Mapda placemark avtomatik yangilanadi (Obx orqali)
    } catch (e) {
      log('❌ Camera update error: $e');
    }
  }

  /// ✅ Camera follow toggle
  void toggleCameraFollow() {
    isCameraFollowing.value = !isCameraFollowing.value;
    log("🎥 Camera follow: ${isCameraFollowing.value ? 'ON' : 'OFF'}");

    if (isCameraFollowing.value && userLocation.value != null) {
      _updateCameraPosition(userLocation.value!);
    }
  }

  /// Server'ga location yuborish
  void _sendLocationToServer(Position pos) {
    final model = LocationModel(
      lat: pos.latitude,
      lng: pos.longitude,
      accuracy: pos.accuracy,
      speed: pos.speed * 3.6,
      bearing: pos.heading,
      orderId: orderId,
      userId: !isDriver ? userId : null,
      driverId: isDriver ? driverId : null,
    );

    try {
      _socketService.sendLocation(model, isDriver: isDriver);
      log('📤 Location sent to server');
    } catch (e) {
      log('❌ Server yuborishda xato: $e');
    }
  }

  Future<bool> _waitForLocationServiceEnabled({int retries = 5}) async {
    for (int i = 0; i < retries; i++) {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) return true;
      await Future.delayed(const Duration(seconds: 1));
    }
    return false;
  }

  Future<void> searchLocation(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }

    try {
      isSearching.value = true;

      final userPos =
          userLocation.value ??
          const Point(latitude: 41.311081, longitude: 69.240562);

      final boundingBox = BoundingBox(
        northEast: Point(
          latitude: userPos.latitude + 10,
          longitude: userPos.longitude + 10,
        ),
        southWest: Point(
          latitude: userPos.latitude - 10,
          longitude: userPos.longitude - 10,
        ),
      );

      log("🔍 Searching for '$query'");

      final (session, resultFuture) = await YandexSuggest.getSuggestions(
        text: query,
        boundingBox: boundingBox,
        suggestOptions: SuggestOptions(
          suggestType: SuggestType.geo,
          userPosition: userPos,
          suggestWords: false,
        ),
      );

      final result = await resultFuture;

      if (result.items != null && result.items!.isNotEmpty) {
        searchResults.assignAll(result.items!);
        log('✅ ${result.items!.length} ta manzil topildi');
      } else {
        searchResults.clear();
      }
    } catch (e) {
      log('❌ Qidiruv xatosi: $e');
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> drawRoute(Point start, Point destination) async {
    try {
      isLoadingRoute.value = true;

      final (session, resultFuture) = await YandexDriving.requestRoutes(
        points: [
          RequestPoint(
            point: start,
            requestPointType: RequestPointType.wayPoint,
          ),
          RequestPoint(
            point: destination,
            requestPointType: RequestPointType.wayPoint,
          ),
        ],
        drivingOptions: const DrivingOptions(routesCount: 1),
      );

      final result = await resultFuture;

      if (result.routes != null && result.routes!.isNotEmpty) {
        final route = result.routes!.first;

        routePolyline.value = PolylineMapObject(
          mapId: const MapObjectId('route_polyline'),
          polyline: Polyline(points: route.geometry.points),
          strokeColor: AppColors.green,
          strokeWidth: 5.0,
          outlineColor: Colors.black,
          outlineWidth: 1.5,
        );

        currentRoute.value = route;
        calculatePrice(route);

        endPoint.value = destination;
        _moveCameraToRoute(route.geometry.points);

        log('✅ Route drawn successfully');
      } else {
        Get.snackbar('Xatolik', 'Yol topilmadi');
      }
    } catch (e) {
      log('❌ Route error: $e');
    } finally {
      isLoadingRoute.value = false;
    }
  }

  void clearRoute() {
    routePolyline.value = null;
    currentRoute.value = null;
    selectedLocation.value = null;

    startPoint.value = null;
    startPointTitle.value = '';
    endPoint.value = null;
    endPointTitle.value = '';

    isCameraFollowing.value = true;
  }

  void calculatePrice(DrivingRoute route) {
    final distanceMeters = route.metadata.weight.distance.value ?? 0.0;
    final distanceKm = distanceMeters / 1000;

    // Example: 5000 sum start + 2500 sum per km
    double price = 5000 + (distanceKm * 2500);

    estimatedPrice.value = price;
    estimatedDistance.value = "${distanceKm.toStringAsFixed(1)} km";
    log("💰 Estimated Price: $price for $distanceKm km");
  }

  void addMockDrivers() {
    final userLoc = userLocation.value;
    if (userLoc == null) return;

    final lat = userLoc.latitude;
    final lng = userLoc.longitude;

    nearbyDrivers.assignAll([
      {
        "id": "mock_driver_1",
        "name": "Andrey",
        "car": "Lacetti",
        "number": "01 A 777 AA",
        "lat": lat + 0.002,
        "lng": lng + 0.002,
        "rating": 4.8
      },
      {
        "id": "mock_driver_2",
        "name": "Jasur",
        "car": "Cobalt",
        "number": "10 B 123 BB",
        "lat": lat - 0.001,
        "lng": lng + 0.003,
        "rating": 4.9
      },
      {
        "id": "mock_driver_3",
        "name": "Diyor",
        "car": "Onix",
        "number": "01 Z 101 ZZ",
        "lat": lat + 0.003,
        "lng": lng - 0.002,
        "rating": 5.0
      }
    ]);
    log("✅ Mock drivers added");

    // Periodic update to make them "move"
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (nearbyDrivers.isEmpty) {
        timer.cancel();
        return;
      }
      final List<Map<String, dynamic>> updated = [];
      final random = math.Random();
      for (var driver in nearbyDrivers) {
        final d = Map<String, dynamic>.from(driver);
        d['lat'] = (d['lat'] as double) + (random.nextDouble() - 0.5) * 0.0002;
        d['lng'] = (d['lng'] as double) + (random.nextDouble() - 0.5) * 0.0002;
        updated.add(d);
      }
      nearbyDrivers.assignAll(updated);
    });
  }

  void startSimulatedTrip(DrivingRoute route) async {
    final points = route.geometry.points;
    log("🚀 Starting simulated trip with ${points.length} points");
    
    for (var point in points) {
      userLocation.value = point;
      _updateCameraPosition(point);
      
      await Future.delayed(const Duration(milliseconds: 500));
    }
    
    log("🏁 Destination reached (Simulated)");
    Get.snackbar("Yetib keldingiz", "Manzilga yetib keldingiz!", backgroundColor: AppColors.green);
  }

  Future<void> fetchNearbyDrivers() async {
    try {
      final userLoc = userLocation.value;
      if (userLoc == null) return;

      final taxiRepo = Get.find<TaxiRepository>();
      final secureStorage = Get.find<SecureStorageService>();
      final token = await secureStorage.read('access_token');
      if (token == null) return;

      final drivers = await taxiRepo.fetchNearbyDrivers(
        lat: userLoc.latitude,
        lng: userLoc.longitude,
        token: token,
      );

      nearbyDrivers.assignAll(drivers);
      log('✅ ${drivers.length} ta nearby driver yuklandi');
    } catch (e) {
      log('❌ Nearby drivers yuklanmadi: $e');
    }
  }

  List<double> getUserStartAndFinishLocation() {
    final start = startPoint.value;
    final end = endPoint.value;

    if (start == null || end == null) {
      throw Exception('Start yoki End location aniqlanmagan');
    }

    return [start.latitude, start.longitude, end.latitude, end.longitude];
  }

  void _moveCameraToRoute(List<Point> points) {
    if (mapController == null || points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLon = points.first.longitude;
    double maxLon = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLon) minLon = point.longitude;
      if (point.longitude > maxLon) maxLon = point.longitude;
    }

    final bounds = BoundingBox(
      northEast: Point(latitude: maxLat + 0.01, longitude: maxLon + 0.01),
      southWest: Point(latitude: minLat - 0.01, longitude: minLon - 0.01),
    );

    mapController!.moveCamera(
      CameraUpdate.newBounds(bounds),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 1.5,
      ),
    );

    isCameraFollowing.value = false;
  }

  void moveToUser() {
    if (userLocation.value == null || mapController == null) return;

    mapController!.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: userLocation.value!, zoom: 17.5),
      ),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 1.5,
      ),
    );

    isCameraFollowing.value = true;
  }

  Future<void> getLocation() async {
    try {
      isLoadingLocation.value = true;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar("Ruxsat kerak", "Joylashuvga ruxsat berilmadi");
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        log("⚠️ Location timeout, using default (Tashkent)");
        return Position(
          latitude: 41.311081,
          longitude: 69.240562,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      });

      userLocation.value = Point(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      speed.value = position.speed * 3.6;
      bearing.value = position.heading;

      log('✅ User location yangilandi');

      moveToUser();
    } catch (e) {
      log('❌ getLocation xatolik: $e');
    } finally {
      isLoadingLocation.value = false;
    }
  }

  void connectToSocket(String socketUrl) {
    try {
      _channel = IOWebSocketChannel.connect(socketUrl);
      log('✅ WebSocket ulandi: $socketUrl');

      _channel!.stream.listen(
        (message) {
          log('📩 Serverdan: $message');
        },
        onError: (e) => log('❌ WebSocket xatolik: $e'),
        onDone: () => log('⚠️ WebSocket yopildi'),
      );
    } catch (e) {
      log('❌ WebSocket ulanishda xato: $e');
    }
  }

  void startSendingLocation({required bool isDriver}) {
    _locationTimer?.cancel();
    _positionStream?.cancel();

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 3,
          ),
        ).listen((pos) {
          speed.value = pos.speed * 3.6;
          bearing.value = pos.heading;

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

          final jsonData = jsonEncode(
            isDriver ? model.toJsonDriver() : model.toJson(),
          );

          if (_channel != null) {
            _channel!.sink.add(jsonData);
            log('📤 Yuborildi');
          }
        });

    log('▶️ Location yuborish boshlandi');
  }

  void stopSendingLocation() {
    _locationTimer?.cancel();
    _positionStream?.cancel();
    log('⏹ Location yuborish toxtatildi');
  }

  void closeSocket() {
    try {
      _channel?.sink.close();
      _channel = null;
      stopSendingLocation();
      log('🔌 WebSocket yopildi');
    } catch (e) {
      log('❌ closeSocket xato: $e');
    }
  }

  void onMapLongTap(Point point) {
    log("🗺️ Map long tapped at: ${point.latitude}, ${point.longitude}");
    selectedLocation.value = point;
    
    // If we are in "selecting destination" mode, set it as endPoint
    if (endPoint.value == null || startPoint.value != null) {
      endPoint.value = point;
      endPointTitle.value = "Tanlangan manzil";
      
      if (startPoint.value != null) {
        drawRoute(startPoint.value!, point);
      }
    }
  }

  Future<void> connectWebSocket({
    required String orderId,
    required String userId,
    required String driverId,
    required bool isDriver,
  }) async {
    this.orderId = orderId;
    this.userId = userId;
    this.driverId = driverId;
    this.isDriver = isDriver;

    log("🔌 WebSocket ulanyapti...");
    await _socketService.connect();
  }

  void disconnectWebSocket() {
    orderId = null;
    _socketService.close();
    log("🔌 WebSocket yopildi");
  }

  @override
  void onClose() {
    _continuousLocationStream?.cancel();
    _positionStream?.cancel();
    closeSocket();
    disconnectWebSocket();
    super.onClose();
  }
}
