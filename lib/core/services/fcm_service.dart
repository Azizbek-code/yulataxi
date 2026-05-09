import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class FcmService extends GetxService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();
  static final ApiClient _apiClient = ApiClient();

  Future<FcmService> init() async {
    try {
      // 1️⃣ Ruxsat so'rash
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      log('User granted permission: ${settings.authorizationStatus}');

      // 2️⃣ Local Notification init
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _localNotif.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
        onDidReceiveNotificationResponse: (response) {
          if (response.payload != null) {
            _handleNavigation(jsonDecode(response.payload!));
          }
        },
      );

      // 3️⃣ Android Channel
      if (Platform.isAndroid) {
        const channel = AndroidNotificationChannel(
          'yula_taxi_channel',
          'Yula Taxi Notifications',
          importance: Importance.max,
          playSound: true,
        );
        await _localNotif.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
      }

      // 4️⃣ Tokenni sozlash
      await _setupToken();

      // 5️⃣ Listeners
      FirebaseMessaging.onMessage.listen(_showForegroundNotification);
      FirebaseMessaging.onMessageOpenedApp.listen((msg) => _handleNavigation(msg.data));
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _handleNavigation(initial.data);

    } catch (e) {
      log("FCM Init ERROR:: $e");
    }
    return this;
  }

  static Future<void> _setupToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveAndSendToken(token);
    }
    _messaging.onTokenRefresh.listen(_saveAndSendToken);
  }

  /// 🚀 Tokenni serverga yuborish (Static metod - AuthController uchun)
  static Future<void> triggerTokenUpdate() async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveAndSendToken(token);
    }
  }

  static Future<void> _saveAndSendToken(String token) async {
    final box = GetStorage();
    await box.write('fcm_token', token);
    
    // AuthController ishlatadigan SecureStorageService dan access_tokenni olamiz
    final storage = Get.find<SecureStorageService>();
    final accessToken = await storage.read('access_token');

    if (accessToken != null) {
      try {
        await _apiClient.post(
          Endpoints.deviceToken,
          data: {
            'token': token,
            'platform': Platform.isIOS ? 'ios' : 'android',
            'lang': Get.locale?.languageCode ?? 'uz',
          },
        );
        log("FCM Token serverga muvaffaqiyatli yuborildi");
      } catch (e) {
        log("Error sending FCM token to server: $e");
      }
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) {
      return;
    }

    await _localNotif.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'yula_taxi_channel',
          'Yula Taxi Notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      payload: jsonEncode(message.data),
    );
  }

  static void _handleNavigation(Map<String, dynamic> data) {
    final String? type = data['type'] ?? data['notificationType'];
    if (type == 'promo') {
      Get.toNamed(RoutePath.promocod);
    } else if (type == 'chat' && data['chat_id'] != null) {
      Get.toNamed(RoutePath.chatDetail, parameters: {'chatId': data['chat_id']});
    } else {
      Get.toNamed(RoutePath.notifications);
    }
  }

  static Future<void> logout() async {
    final box = GetStorage();
    final token = box.read('fcm_token');
    if (token != null) {
      try {
        await _apiClient.delete(Endpoints.deleteDeviceToken(token));
      } catch (e) {
        log("Error removing FCM token: $e");
      }
    }
    await _messaging.deleteToken();
    await box.remove('fcm_token');
  }
}
