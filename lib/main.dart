import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/di/get_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();
  DependencyInjection.init();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  configLoading();

  runApp(const YulaTaxi());

  Future.delayed(Duration.zero, () async {
    final authController = Get.find<AuthController>();
    await authController.checkAuthStatus();
  });
}

void configLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.circle
    ..loadingStyle = EasyLoadingStyle.custom
    ..indicatorSize = 45.0
    ..radius = 12.0
    ..backgroundColor = AppColors.white
    ..indicatorColor = AppColors.green
    ..textColor = Colors.black87
    ..userInteractions = false
    ..dismissOnTap = true;
}
