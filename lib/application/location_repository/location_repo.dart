import 'dart:developer';
import 'package:yula/core/all_file_path/all_file_path.dart';

class LocationRepo {
  final Dio dio;

  LocationRepo(this.dio);

  Future<void> saveDriverLocation(LocationModel location) async {
    await dio.post(AppAndpoint.baseUrl, data: location.toJsonDriver());
  }

  Future<void> savePassengerLocation(LocationModel location) async {
    log('start savePassengerLocation  ');
    await dio.post(AppAndpoint.taxiLocationSaveDriver, data: location.toJson());
  }
}
