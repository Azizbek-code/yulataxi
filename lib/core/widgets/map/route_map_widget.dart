import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:get/get.dart';

class LocationResultItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const LocationResultItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.location_on, color: Colors.green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      onTap: onTap,
    );
  }
}

class RouteMapWidget extends StatefulWidget {
  final Point startPoint;
  final Point endPoint;

  const RouteMapWidget({
    super.key,
    required this.startPoint,
    required this.endPoint,
  });

  @override
  State<RouteMapWidget> createState() => _RouteMapWidgetState();
}

class _RouteMapWidgetState extends State<RouteMapWidget> {
  YandexMapController? _mapController;
  PolylineMapObject? _routePolyline;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _requestRoute();
  }

  Future<void> _requestRoute() async {
    try {
      final result = await YandexDriving.requestRoutes(
        points: [
          RequestPoint(
            point: widget.startPoint,
            requestPointType: RequestPointType.wayPoint,
          ),
          RequestPoint(
            point: widget.endPoint,
            requestPointType: RequestPointType.wayPoint,
          ),
        ],
        drivingOptions: const DrivingOptions(routesCount: 1),
      );

      final drivingSession = result.$1;
      final drivingResult = await result.$2;

      if (drivingResult.routes != null && drivingResult.routes!.isNotEmpty) {
        final route = drivingResult.routes!.first;

        setState(() {
          _routePolyline = PolylineMapObject(
            mapId: const MapObjectId('route_polyline'),
            polyline: Polyline(points: route.geometry.points),
            strokeColor: AppColors.green,
            strokeWidth: 4,
            outlineWidth: 4,
          );
          _isLoading = false;
        });

        _moveToRoute();
      } else {
        setState(() => _isLoading = false);
        Get.snackbar('Error', 'Route not found');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'An error occurred: $e');
    }
  }

  void _moveToRoute() {
    if (_mapController == null || _routePolyline == null) return;

    final bounds = BoundingBox(
      northEast: _findNorthEast(),
      southWest: _findSouthWest(),
    );

    _mapController!.moveCamera(
      CameraUpdate.newBounds(bounds),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 1.5,
      ),
    );
  }

  Point _findNorthEast() {
    double maxLat = widget.startPoint.latitude;
    double maxLon = widget.startPoint.longitude;

    for (var point in _routePolyline?.polyline.points ?? []) {
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude > maxLon) maxLon = point.longitude;
    }

    return Point(latitude: maxLat + 0.01, longitude: maxLon + 0.01);
  }

  Point _findSouthWest() {
    double minLat = widget.startPoint.latitude;
    double minLon = widget.startPoint.longitude;

    for (var point in _routePolyline?.polyline.points ?? []) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.longitude < minLon) minLon = point.longitude;
    }

    return Point(latitude: minLat - 0.01, longitude: minLon - 0.01);
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : YandexMap(
            onMapCreated: (controller) {
              _mapController = controller;
              _moveToRoute();
            },
            mapObjects: [
              if (_routePolyline != null) _routePolyline!,
              PlacemarkMapObject(
                mapId: const MapObjectId('start_point'),
                point: widget.startPoint,
                icon: PlacemarkIcon.single(
                  PlacemarkIconStyle(
                    image: BitmapDescriptor.fromAssetImage(
                      'assets/png/ic_dest.png',
                    ),
                    scale: 0.5,
                  ),
                ),
              ),
              PlacemarkMapObject(
                mapId: const MapObjectId('end_point'),
                point: widget.endPoint,
                icon: PlacemarkIcon.single(
                  PlacemarkIconStyle(
                    image: BitmapDescriptor.fromAssetImage(
                      'assets/png/ic_dropoff.png',
                    ),
                    scale: 0.5,
                  ),
                ),
              ),
            ],
          );
  }
}
