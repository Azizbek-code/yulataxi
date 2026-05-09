import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/di/get_injection.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await dotenv.load(fileName: ".env");
  await GetStorage.init();
  await DependencyInjection.init();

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
