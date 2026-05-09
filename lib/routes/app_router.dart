import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/ui/chat/chat_list.dart';
import 'package:yula/ui/order_history/order_history.dart';
import 'package:yula/ui/notifications/notifications_page.dart';
import 'package:yula/features/driver/screens/driver_home_screen.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    try {
      final authController = Get.find<AuthController>();
      final isLoggedIn = authController.isAuthenticated.value;

      log("🔐 AuthMiddleware: isLoggedIn = $isLoggedIn, route = $route");
      if (!isLoggedIn) {
        // ✅ Agar Sign In yoki Sign Up sahifada bo'lsa, o'tkazib yuborish
        if (route == RoutePath.signIn || route == RoutePath.signUp) {
          return null; // Hozirgi sahifada qolish
        }

        log("❌ Not logged in, redirecting to Sign In");
        return const RouteSettings(name: RoutePath.signIn);
      }
      if (isLoggedIn) {
        if (route == RoutePath.signIn || route == RoutePath.signUp) {
          log("✅ Already logged in, redirecting to Home");
          return const RouteSettings(name: RoutePath.home);
        }

        // ✅ Aks holda, kerakli sahifaga o'tkazish
        log("✅ Logged in, allow navigation to: $route");
        return null;
      }

      // ✅ Default: o'tkazib yuborish
      return null;
    } catch (e) {
      // ❌ AuthController topilmasa, Sign In ga yo'naltirish
      log("⚠️ AuthMiddleware error: $e");
      return const RouteSettings(name: RoutePath.signIn);
    }
  }
}
/*

🧭 1️⃣ Oddiy pop (orqaga qaytish)
Get.back();


Bu — Navigator.pop(context) ning ekvivalenti.
Agar parametr uzatsang:

Get.back(result: "some data");


va oldingi sahifada:

final result = await Get.to(SomePage());


deb natijani qabul qilishing mumkin.

🧭 2️⃣ Pop va yangi sahifaga o‘tish

Agar bir vaqtning o‘zida pop qilib boshqa sahifaga o‘tmoqchi bo‘lsang:

Get.back();
 orqaga qaytsa boladi 
Get.toNamed(RouteName.home);


yoki qisqa shaklda (avvalgi sahifani o‘chirib yangi ochish uchun):

Get.offNamed(RouteName.home);


Bu Navigator.pushReplacementNamed() ga o‘xshaydi.

🧭 3️⃣ Pop qilinadigan sahifa sonini boshqarish

Masalan, 3 ta sahifani birdaniga yopmoqchi bo‘lsang:

Get.close(3);

🧭 4️⃣ To‘liq pop (barcha stackni tozalash)

Agar barcha sahifani yopib yangi sahifani ochmoqchi bo‘lsang:

Get.offAllNamed(RouteName.home);

🧭 5️⃣ Orqaga qaytishdan oldin tasdiqlash (confirm dialog bilan)
Future<bool> _onWillPop() async {
  return await Get.dialog(

*/

sealed class AppRouter {
  static final back = Get.back();

  static final pages = [
    GetPage(name: RoutePath.forgotPassword, page: () => const ForgotPassword()),
    GetPage(name: RoutePath.addCard, page: () => const AddCard()),
    GetPage(name: RoutePath.noInternetPage, page: () => const NoInternetPage()),
    GetPage(name: RoutePath.promocod, page: () => const Promocod()),
    GetPage(name: RoutePath.addPromocod, page: () => const AddPromocod()),
    GetPage(name: RoutePath.support, page: () => const Support()),
    GetPage(name: RoutePath.faqs, page: () => const Faqs()),
    GetPage(name: RoutePath.carAccident, page: () => const CarAccident()),
    GetPage(name: RoutePath.contactSupport, page: () => const ContactSupport()),
    GetPage(name: RoutePath.chatList, page: () => const ChatListScreen()),
    GetPage(name: RoutePath.orderHistory, page: () => const OrderHistory()),
    GetPage(name: RoutePath.notifications, page: () => const NotificationsPage()),
    GetPage(name: RoutePath.driver, page: () => const DriverHomeScreen()),
    GetPage(
      name: RoutePath.verifyCode,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>;
        final email = arguments['email'] ?? arguments['phone'] ?? '';
        return VerifyCode(email: email.toString());
      },
    ),

    GetPage(
      name: RoutePath.edtProfil,
      page: () {
        final UserEditModel userEditModel = Get.arguments as UserEditModel;

        return EditProfile(userEditModel: userEditModel);
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: RoutePath.resetPassword,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>;
        final phone = arguments['phone'] ?? arguments['email'] ?? '';
        return ResetPassword(email: phone.toString());
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: RoutePath.signIn,
      page: () => const SignIn(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: RoutePath.signInWithPhone,
      page: () => const SignInWithPhone(),
    ),
    GetPage(name: RoutePath.profile, page: () => const Profile()),
    GetPage(
      name: RoutePath.signUp,
      page: () => const SignUp(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: RoutePath.home,
      page: () => const Home(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(name: RoutePath.splash, page: () => const SplashPage()),
  ];
}
