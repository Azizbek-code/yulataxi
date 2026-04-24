import 'package:get/get.dart';
import 'package:yula/application/auth/auth_repository_impl.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/services/notification_service.dart';

class DependencyInjection {
  static void init() {
    // 1️⃣ Dio instance (asosiy API client)
    Get.lazyPut<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: AppAndpoint.baseUrl, // ✅ Global base URL
          connectTimeout: const Duration(seconds: 40),
          receiveTimeout: const Duration(seconds: 40),
          responseType: ResponseType.json,
        ),
      ),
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
    Get.lazyPut<ForgotPasswordUseCase>(
      () => ForgotPasswordUseCase(Get.find<AuthRepository>()),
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

    // 6️⃣ User Remote Data Source
    Get.lazyPut<UserRemoteDataSource>(
      () => UserRemoteDataSource(
        dio: Get.find<Dio>(),
        secureStorage: Get.find<SecureStorageService>(),
      ),
      fenix: true,
    );

    // 8️⃣ User Controller
    Get.lazyPut<UserController>(
      () => UserController(Get.find<UserRepository>()),
      fenix: true,
    );

    // 9️⃣ Qo‘shimcha servislar va kontrollerlar
    Get.lazyPut<ImagePickerService>(() => ImagePickerService(), fenix: true);
    Get.lazyPut<CallService>(() => CallServiceImpl(), fenix: true);
    //Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
    Get.lazyPut<LocationController>(() => LocationController(), fenix: true);
    Get.lazyPut<ConnectivityController>(
      () => ConnectivityController(),
      fenix: true,
    );

    Get.put<AuthController>(
      AuthController(
        loginUseCase: Get.find<LoginUseCase>(),
        logoutUseCase: Get.find<LogoutUseCase>(),
        forgotPasswordUseCase: Get.find<ForgotPasswordUseCase>(),
        secureStorage: Get.find<SecureStorageService>(),
      ),
      permanent: true, // saqlanadi
    );

    //  Locale Controller (til sozlamalari)
    Get.put(LocaleController(), permanent: true);
    // ✅ Bu controllerlar faqat kerak bo'lganda yuklanadi
    Get.lazyPut<ImagePickerService>(() => ImagePickerService(), fenix: true);
    Get.lazyPut<CallService>(() => CallServiceImpl(), fenix: true);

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
