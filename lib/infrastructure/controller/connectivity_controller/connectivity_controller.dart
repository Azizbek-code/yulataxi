import 'dart:developer';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'dart:io';

class ConnectivityController extends GetxController {
  var hasInternet = false
      .obs; // 🔹 internet mavjudmi (true/false) — faqat tarmoq emas, real internet
  bool canNavigate =
      false; // 🔹 Splash tugamaguncha sahifa almashtirmaslik uchun

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void onInit() {
    super.onInit();
    initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  /// Dastlabki tekshiruv (App ochilganda)
  Future<void> initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      await _updateConnectionStatus(results);
    } on PlatformException catch (e) {
      log('Ulanish holatini olib bo\'lmadi: $e');
      await _updateConnectionStatus([ConnectivityResult.none]);
    }
  }

  /// Internet mavjudligini real tekshirish
  Future<bool> _checkRealInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    }
    return false;
  }

  /// Asosiy holatni yangilovchi funksiya
  Future<void> _updateConnectionStatus(List<ConnectivityResult> results) async {
    final ConnectivityResult result = results.isEmpty
        ? ConnectivityResult.none
        : results.first;

    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        final online = await _checkRealInternet();
        hasInternet.value = online;

        if (online) {
          log("🌐 Internet mavjud");
          if (canNavigate && Get.currentRoute == RoutePath.noInternetPage) {
            Get.back();
          }
        } else {
          log("🚫 Tarmoq bor, lekin internet yo‘q");
          if (canNavigate && Get.currentRoute != RoutePath.noInternetPage) {
            Get.offAllNamed(RoutePath.noInternetPage);
          }
        }
        break;

      case ConnectivityResult.none:
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.other:
        hasInternet.value = false;
        log("📴 Hech qanday tarmoq yo‘q");
        if (canNavigate && Get.currentRoute != RoutePath.noInternetPage) {
          Get.offAllNamed(RoutePath.noInternetPage);
        }
        break;

      case ConnectivityResult.vpn:
        // Ba'zida VPN bilan ham internet bor bo‘ladi
        final online = await _checkRealInternet();
        hasInternet.value = online;
        if (online) {
          if (canNavigate && Get.currentRoute == RoutePath.noInternetPage) {
            Get.back();
          }
        } else {
          if (canNavigate && Get.currentRoute != RoutePath.noInternetPage) {
            Get.offAllNamed(RoutePath.noInternetPage);
          }
        }
        break;
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
