import 'dart:developer';
import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart' hide Order, TaxiCategory;
import 'package:yula/features/orders/orders_controller.dart';
import 'package:yula/core/widgets/navigation_panel.dart';
import 'package:yula/ui/driver/driver.dart';
import 'package:yula/features/driver/screens/driver_home_screen.dart';
import 'package:yula/infrastructure/models/taxi_category/taxi_category_model.dart';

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

  late final OrdersController _ordersController;

  @override
  void initState() {
    super.initState();
    _locationController = Get.put(LocationController());
    _ordersController = Get.put(OrdersController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationFlow();
    });
  }

  Future<void> _initLocationFlow() async {
    _isLocationEnabled = await Geolocator.isLocationServiceEnabled();

    if (_isLocationEnabled) {
      await _locationController.getLocation();
      _locationController.fetchNearbyDrivers();
    }

    if (mounted) setState(() {});

    _serviceStatusSub = Geolocator.getServiceStatusStream().listen((status) {
      if (status == ServiceStatus.enabled) {
        _isLocationEnabled = true;
        _locationController.getLocation();
      } else {
        _isLocationEnabled = false;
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
    return Obx(() {
      if (_authController.userRole.value == 'driver') {
        return const DriverHomeScreen();
      }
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
            IconButton(
              onPressed: () => Get.toNamed(RoutePath.notifications),
              icon: const Icon(Icons.notifications_none_rounded, color: AppColors.black),
            ),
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
    });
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
              onMapLongTap: _locationController.onMapLongTap,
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
            if (_locationController.currentRoute.value != null && _ordersController.currentOrderId.value == null) {
              return _buildOrderSelectionCard(context);
            }
            return _locationController.currentRoute.value != null
                ? const NavigationPanel()
                : const SizedBox.shrink();
          }),
        ),
      ],
    );
  }

  Widget _buildOrderSelectionCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 100,
            child: Obx(() => ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _ordersController.categories.length,
              itemBuilder: (context, index) {
                final cat = _ordersController.categories[index];
                final isSelected = _ordersController.selectedCategory.value?.id == cat.id;
                return GestureDetector(
                  onTap: () {
                    _ordersController.selectedCategory.value = cat;
                    _calculatePrice();
                  },
                  child: Container(
                    width: 90,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.green.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isSelected ? AppColors.green : Colors.grey[200]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.local_taxi, size: 32),
                        const SizedBox(height: 4),
                        Text(cat.name ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Text("${int.tryParse(cat.price ?? '0') ?? 0} so'm", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            )),
          ),
          const SizedBox(height: 20),
          Obx(() {
            final preview = _ordersController.pricePreview.value;
            if (preview == null) return const SizedBox.shrink();
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${preview.distanceKm} km • ${preview.estimatedMinutes} min", style: const TextStyle(color: Colors.grey)),
                Text("${preview.finalPrice.toInt()} so'm", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.green)),
              ],
            );
          }),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: () {
                final start = _locationController.startPoint.value;
                final end = _locationController.endPoint.value;
                if(start != null && end != null) {
                  _ordersController.createOrder(start.latitude, start.longitude, end.latitude, end.longitude, 'cash');
                }
              },
              child: const Text("TAKSI CHAQIRISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _calculatePrice() {
    final start = _locationController.startPoint.value;
    final end = _locationController.endPoint.value;
    if(start != null && end != null) {
      _ordersController.getPricePreview(start.latitude, start.longitude, end.latitude, end.longitude);
    }
  }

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
                image: BitmapDescriptor.fromAssetImage('assets/png/car_top.png'),
                scale: 0.5,
              ),
            ),
          ),
        );
      }
    }

    return objects;
  }
}
