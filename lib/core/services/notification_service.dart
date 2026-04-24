import 'package:permission_handler/permission_handler.dart';

class NotificationPermissionService {
  /// 📢 Ruxsatni tekshirish yoki so‘rash
  Future<bool> requestPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) {
      return true;
    } else {
      final result = await Permission.notification.request();
      return result.isGranted;
    }
  }

  /// 🔍 Faqat mavjud holatni tekshirish
  Future<bool> isGranted() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }
}
