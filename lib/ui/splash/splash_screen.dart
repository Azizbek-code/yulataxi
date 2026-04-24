import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      final bool isAuth = await _authController.checkAuthStatus();
      final bool isLoggedIn = isAuth;

      log("👤 User isAuth => $isLoggedIn");

      if (!mounted) return;

      if (isLoggedIn) {
        Get.offAllNamed(RoutePath.home);
      } else {
        Get.offAllNamed(RoutePath.signInWithPhone);
      }
    } catch (e, s) {
      log(" Splash checkAuth error: $e");
      log(" StackTrace: $s");

      if (mounted) {
        Get.offAllNamed(RoutePath.signInWithPhone);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: AppDimens.height10,
        title: Text(context.l10n!.loading),
      ),
      backgroundColor: AppColors.white,
      body: const Loading(),
    );
  }
}
