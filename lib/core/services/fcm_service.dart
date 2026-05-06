import 'dart:developer';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:yula/routes/route_name.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  log('Background message: ${message.messageId}');
}

class FcmService {
  static final _messaging = FirebaseMessaging.instance;
  static final _localNotif = FlutterLocalNotificationsPlugin();
  static final _apiClient = ApiClient();

  static Future<void> init({
    required String accessToken,
    required String lang,
  }) async {
    // Ruxsat so'rash
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    // Local notifications kanalini sozlash
    const androidChannel = AndroidNotificationChannel(
      'taxi_channel',
      'Taxi Notifications',
      importance: Importance.high,
    );
    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // Local notifications init
    await _localNotif.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        _routeByType(response.payload ?? '');
      },
    );

    // FCM tokenni olish va backendga yuborish
    final token = await _messaging.getToken();
    if (token != null) {
      await registerDeviceToken(
        accessToken: accessToken,
        token: token,
        platform: Platform.isIOS ? 'ios' : 'android',
        lang: lang,
      );
    }

    // Token yangilanganda avtomatik yuborish
    _messaging.onTokenRefresh.listen((newToken) async {
      await registerDeviceToken(
        accessToken: accessToken,
        token: newToken,
        platform: Platform.isIOS ? 'ios' : 'android',
        lang: lang,
      );
    });

    // App ochiq paytda kelgan xabarlarni ko'rsatish
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // Bildirishnomaga bosilganda (app background)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _routeByType(message.data['type'] ?? '');
    });

    // App o'chirilgan paytda bildirishnomadan ochilganda
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      _routeByType(initial.data['type'] ?? '');
    }
  }

  static Future<void> registerDeviceToken({
    required String accessToken,
    required String token,
    String platform = 'android',
    String lang = 'uz',
  }) async {
    try {
      await _apiClient.post(
        Endpoints.deviceToken,
        data: {
          'token': token,
          'platform': platform,
          'lang': lang,
        },
      );
    } catch (e) {
      log("Error registering device token: $e");
    }
  }

  static Future<void> removeDeviceToken({
    required String accessToken,
    required String token,
  }) async {
    try {
      await _apiClient.delete(Endpoints.deleteDeviceToken(token));
    } catch (e) {
      log("Error removing device token: $e");
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _localNotif.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'taxi_channel',
          'Taxi Notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['type'],
    );
  }

  static void _routeByType(String type) {
    // Navigatsiya mantiqi
    log("Navigating to route for type: $type");
    
    switch (type) {
      case 'order_accepted':
      case 'order_on_the_way':
      case 'order_completed':
      case 'order_cancelled':
      case 'order_assigned':
        Get.toNamed(RoutePath.home); 
        break;
      case 'promo':
        Get.toNamed(RoutePath.promocod);
        break;
      default:
        Get.toNamed(RoutePath.notifications);
    }
  }

  // Logout paytida tokenni o'chirish
  static Future<void> logout({required String accessToken}) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await removeDeviceToken(
        accessToken: accessToken,
        token: token,
      );
    }
    await _messaging.deleteToken();
  }
}
