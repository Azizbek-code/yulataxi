import 'dart:developer';
import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/widgets/navigation_panel.dart';
import 'package:yula/ui/driver/driver.dart';

String address = '';
String country = '';
bool back = false;
const userLocationImage = "assets/png/image.png";

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _secureStorage = Get.find<SecureStorageService>();
  final _authController = Get.find<AuthController>();

  late final LocationController _locationController;

  StreamSubscription<ServiceStatus>? _serviceStatusSub;
  bool _isLocationEnabled = false;

  @override
  void initState() {
    super.initState();
    _locationController = Get.put(LocationController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationFlow();
    });
  }

  Future<void> _initLocationFlow() async {
    _isLocationEnabled = await Geolocator.isLocationServiceEnabled();

    if (_isLocationEnabled) {
      await _locationController.getLocation();
      _locationController.fetchNearbyDrivers(); // Fetch nearby drivers
    }

    if (mounted) setState(() {});

    _serviceStatusSub = Geolocator.getServiceStatusStream().listen((status) {
      if (status == ServiceStatus.enabled) {
        _isLocationEnabled = true;
        log("GPS kuzatish $_isLocationEnabled");
        _locationController.getLocation();
      } else {
        _isLocationEnabled = false;
        log("GPS kuzatish $_isLocationEnabled");
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _serviceStatusSub?.cancel();
    super.dispose();
  }

  void _onTaxiCall({required BuildContext context}) async {
    log(
      "(HOME) current user role is passanger  ${_authController.isPassenger}",
    );
    log("🚖 Taxi chaqirish bosildi");
    if (Get.isBottomSheetOpen ?? false) Get.back();

    await Future.delayed(const Duration(milliseconds: 500));

    Get.bottomSheet(
      _authController.isPassenger
          ? const SearchLocationSheet()
          : const Driver(),
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        leading: GestureDetector(
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          child: AppIcon.openDrawer,
        ),
        title: const Text("Yula Taxi "),
        color: AppColors.transparent,
        action: [
          AppDimens.width20,
          IconButton(
            onPressed: () => openLanguageSheet(context),
            icon: buildLangIcon(context),
          ),
          AppDimens.width20,
        ],
      ),
      drawer: UserDrawer(secureStorage: _secureStorage, mounted: mounted),
      backgroundColor: AppColors.white,
      body: _buildMapUI(context),
    );
  }

  Widget _buildMapUI(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Obx(() {
            if (_locationController.isLoadingLocation.value) {
              return const Loading();
            }

            final mapObjects = _buildMapObjects();

            return YandexMap(
              onMapCreated: (controller) async {
                _locationController.mapController = controller;
                await Future.delayed(const Duration(milliseconds: 200));
                _locationController.moveToUser();
              },
              mapObjects: mapObjects,
            );
          }),
        ),

        // Location button
        Positioned(
          right: 16,
          bottom: 370,
          child: FloatingActionButton(
            heroTag: 'location_btn',
            mini: true,
            backgroundColor: AppColors.white,
            onPressed: _locationController.moveToUser,
            child: AppIcon.locationBlack,
          ),
        ),

        // Camera follow toggle button
        Positioned(
          right: 16,
          bottom: 320,
          child: Obx(
            () => FloatingActionButton(
              heroTag: 'follow_btn',
              mini: true,
              backgroundColor: _locationController.isCameraFollowing.value
                  ? AppColors.green
                  : AppColors.white,
              onPressed: _locationController.toggleCameraFollow,
              child: Icon(
                _locationController.isCameraFollowing.value
                    ? Icons.location_on
                    : Icons.location_off,
                color: _locationController.isCameraFollowing.value
                    ? AppColors.white
                    : AppColors.black,
              ),
            ),
          ),
        ),

        Positioned(
          left: 16,
          right: 16,
          bottom: 40,
          child: Button(
            txt: context.l10n!.callTaxi,
            onTap: () => _onTaxiCall(context: context),
          ),
        ),

        // Navigation panel
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Obx(() {
            return _locationController.currentRoute.value != null
                ? const NavigationPanel()
                : const SizedBox.shrink();
          }),
        ),
      ],
    );
  }

  /// ✅ Map objects'ni build qilish (REACTIVE)
  List<MapObject> _buildMapObjects() {
    final objects = <MapObject>[];

    // User location marker
    final userLoc = _locationController.userLocation.value;
    if (userLoc != null) {
      objects.add(
        PlacemarkMapObject(
          mapId: const MapObjectId('user_location'),
          point: userLoc,
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromAssetImage(userLocationImage),
              scale: 0.5,
              rotationType: RotationType.rotate,
            ),
          ),
          direction: _locationController.bearing.value,
          onTap: (_, __) {
            log("📍 User location: $userLoc");
          },
        ),
      );
    }

    final selectedLoc = _locationController.selectedLocation.value;
    if (selectedLoc != null) {
      objects.add(
        PlacemarkMapObject(
          mapId: const MapObjectId('selected_location'),
          point: selectedLoc,
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromAssetImage(userLocationImage),
              scale: 0.5,
            ),
          ),
          onTap: (_, __) {
            log("📍 Destination: $selectedLoc");
          },
        ),
      );
    }

    // Route polyline
    final routePoly = _locationController.routePolyline.value;
    if (routePoly != null) {
      objects.add(routePoly);
    }

    // Nearby drivers
    for (var driver in _locationController.nearbyDrivers) {
      final lat = driver['lat'] as double?;
      final lng = driver['lng'] as double?;
      if (lat != null && lng != null) {
        objects.add(
          PlacemarkMapObject(
            mapId: MapObjectId('driver_${driver['id']}'),
            point: Point(latitude: lat, longitude: lng),
            icon: PlacemarkIcon.single(
              PlacemarkIconStyle(
                image: BitmapDescriptor.fromAssetImage('assets/png/car_top.png'), // Driver car icon
                scale: 0.5,
              ),
            ),
            onTap: (_, __) {
              log("🚗 Driver: ${driver['id']}");
            },
          ),
        );
      }
    }

    return objects;
  }
}
