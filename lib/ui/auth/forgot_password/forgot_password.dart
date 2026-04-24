import 'dart:developer';

import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController _emailController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();
  String _locale = "uz";
  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();

    log("email  $email");

    if (email.isEmpty || email.length < 11) {
      AppDialog.error(
        context: context,
        content: context.l10n!.requiredInput,
        title: context.l10n!.error,
      );
      return;
    }

    log("current l10n $_locale");

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppAndpoint.baseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      const url = AppAndpoint.authForgotPassword;
      final requestData = {"email": email, "lang": _locale};

      log(" URL: https://yulla.uz$url");
      log(" Email: $email");
      log(" Language: $_locale");
      log(" Request body: $requestData");
      log(" Timeout: 60 sekund");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      await EasyLoading.show(status: 'Yuborilmoqda...');

      final startTime = DateTime.now();
      final response = await dio.post(url, data: requestData);
      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      log(" Status code: ${response.statusCode}");
      log(" Response time: ${duration.inMilliseconds}ms");
      log(" Response data: ${response.data}");

      final message = response.data['message'] ?? 'No message';
      final statusCode = response.statusCode ?? 500;

      if (statusCode == 200 || statusCode == 201) {
        await EasyLoading.dismiss();

        // ✅ Success case
        Get.snackbar(context.l10n!.send, message, colorText: AppColors.green);
        Get.toNamed(RoutePath.resetPassword, arguments: {'email': email});
      } else if (statusCode == 400 || statusCode == 404) {
        // ⚠️ User not found / bad request
        await EasyLoading.dismiss();

        Get.snackbar(context.l10n!.error, message, colorText: AppColors.red);
      } else {
        await EasyLoading.dismiss();
        Get.snackbar(
          context.l10n!.error,
          "Unknown error occurred ($statusCode)",
          colorText: AppColors.red,
        );
      }
    } on DioException catch (e) {
      await EasyLoading.dismiss();

      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("❌ FORGOT PASSWORD ERROR");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("🔴 Error type: ${e.type}");
      log("💬 Error message: ${e.message}");

      final response = e.response;

      if (response != null) {
        log("📥 Response status: ${response.statusCode}");
        log("📦 Response data: ${response.data}");
        log("🔍 Response headers: ${response.headers}");

        final statusCode = response.statusCode ?? 0;
        final message = response.data?['message'] ?? "Something went wrong";

        if (statusCode == 404) {
          log("⚠️ 404: User not found");
          Get.snackbar(
            context.l10n!.userNotFound,
            message,
            colorText: AppColors.red,
            duration: const Duration(seconds: 5),
          );
        } else if (statusCode == 400) {
          log("⚠️ 400: Bad request");
          Get.snackbar(
            context.l10n!.error,
            message,
            colorText: AppColors.red,
            duration: const Duration(seconds: 5),
          );
        } else {
          log("⚠️ $statusCode: Unknown error");
          Get.snackbar(
            context.l10n!.error,
            "$message ($statusCode)",
            colorText: AppColors.red,
            duration: const Duration(seconds: 5),
          );
        }
      } else {
        log("⚠️ No response from server");

        // Timeout xatosi
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          log("⏱️ TIMEOUT: Server javob bermadi (60 sekund)");
          Get.snackbar(
            'Timeout',
            'Server javob bermadi. Iltimos, qayta urinib ko\'ring.',
            colorText: AppColors.red,
            duration: const Duration(seconds: 5),
          );
        } else {
          log("🔴 Connection error: No response");
          Get.snackbar(
            context.l10n!.error,
            'Server bilan bog\'lanishda xatolik. Internet ulanishingizni tekshiring.',
            colorText: AppColors.red,
            duration: const Duration(seconds: 5),
          );
        }
      }
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    } catch (e, s) {
      await EasyLoading.dismiss();

      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("❌ UNKNOWN ERROR");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("Error: $e");
      log("Stacktrace: $s");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      Get.snackbar(
        context.l10n!.error,
        'Noma\'lum xatolik yuz berdi',
        colorText: AppColors.red,
        duration: const Duration(seconds: 5),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        title: Text(
          "Parolni tiklash email bilan",
          style: AppTextStyle.forAppBar,
        ),
      ),
      body: Padding(
        padding: AppDimens.p12,
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: AppDimens.d303,
                  height: 650,
                  child: Column(
                    children: [
                      AppDimens.height40,
                      Input(
                        hintText: context.l10n!.email,
                        text: context.l10n!.email,
                        controller: _emailController,
                      ),

                      AppDimens.height40,
                      Button(txt: context.l10n!.send, onTap: _handleLogin),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
