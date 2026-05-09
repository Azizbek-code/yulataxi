import 'package:get/get.dart';
import 'package:yula/application/auth/auth_repository_impl.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/services/notification_service.dart';
import 'package:yula/features/driver/controllers/driver_controller.dart';
import 'package:yula/features/orders/orders_controller.dart';
import 'package:yula/features/orders/order_socket_service.dart';

class DependencyInjection {
  static Future<void> init() async {
    // 0️⃣ API Client va Storage
    Get.put(ApiClient(), permanent: true);
    Get.put(TokenStorage(), permanent: true);
    Get.put(SocketService(), permanent: true);
    Get.put(OrderSocketService(), permanent: true);

    // Init OrderSocketService
    Get.find<OrderSocketService>().init();

    // 1️⃣ Dio instance (asosiy API client)
    Get.lazyPut<Dio>(
      () => Get.find<ApiClient>().dio,
      fenix: true,
    );

    // 2️⃣ Secure Storage (tokenlar, foydalanuvchi ma’lumotlarini saqlash uchun)
    Get.lazyPut<SecureStorageService>(
      () => SecureStorageService(),
      fenix: true,
    );

    // 3️⃣ Auth Remote Data Source
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(Get.find<Dio>()),
      fenix: true,
    );

    // 4️⃣ Auth Repository
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        Get.find<AuthRemoteDataSource>(),
        Get.find<SecureStorageService>(),
      ),

      fenix: true,
    );
    Get.lazyPut(() => NotificationPermissionService(), fenix: true);
    // 5️⃣ Auth Use Cases
    Get.lazyPut<LoginUseCase>(
      () => LoginUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );
    Get.lazyPut<LogoutUseCase>(
      () => LogoutUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );
    Get.lazyPut<UserRemoteDataSource>(
      () => UserRemoteDataSource(
        dio: Get.find<Dio>(),
        secureStorage: Get.find<SecureStorageService>(),
      ),
      fenix: true,
    );
    //Get.lazyPut(() => UserRepository(Get.find<SecureStorageService>()));
    Get.put(ConnectivityController(), permanent: true);

    Get.put(LocationService());
    await Get.putAsync(() => FcmService().init());
    Get.lazyPut<UserRepository>(
      () => UserRepository(
        Get.find<UserRemoteDataSource>(),
        Get.find<SecureStorageService>(),
      ),
      fenix: true,
    );

    Get.lazyPut<UserController>(
      () => UserController(Get.find<UserRepository>()),
      fenix: true,
    );

    // 9️⃣ Qo‘shimcha servislar va kontrollerlar
    Get.lazyPut<ImagePickerService>(() => ImagePickerService(), fenix: true);
    Get.lazyPut<CallService>(() => CallServiceImpl(), fenix: true);
    //Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
    Get.lazyPut<LocationController>(() => LocationController(), fenix: true);
    Get.lazyPut<OrdersController>(() => OrdersController(), fenix: true);
    Get.lazyPut<DriverController>(() => DriverController(), fenix: true);

    Get.put<AuthController>(
      AuthController(
        authRepository: Get.find<AuthRepository>(),
        secureStorage: Get.find<SecureStorageService>(),
      ),
      permanent: true,
    );

    //  Locale Controller (til sozlamalari)
    Get.put(LocaleController(), permanent: true);

    //  Chat Service & Controller
    Get.lazyPut<ChatService>(
      () => ChatService(
        dio: Get.find<Dio>(),
        storage: Get.find<SecureStorageService>(),
      ),
      fenix: true,
    );
    Get.put(LocationSocketController(), permanent: true);
    Get.put(TaxiRepository(), permanent: true);
    Get.lazyPut<ChatController>(
      () => ChatController(
        chatService: Get.find<ChatService>(),
        localeController: Get.find<LocaleController>(),
      ),
      fenix: true,
    );

    // 💳 Card Repository & Controller
    Get.lazyPut<CardRepository>(
      () => CardRepository(secureStorage: Get.find<SecureStorageService>()),
      fenix: true,
    );
    Get.lazyPut<CardController>(
      () => CardController(cardRepository: Get.find<CardRepository>()),
      fenix: true,
    );

    // 🔐 Password Reset Repository & Use Case
    Get.lazyPut<PasswordResetRepository>(
      () => PasswordResetRepositoryImpl(dio: Get.find<Dio>()),
      fenix: true,
    );
    Get.lazyPut<PasswordResetUseCase>(
      () => PasswordResetUseCase(Get.find<PasswordResetRepository>()),
      fenix: true,
    );
  }
}
