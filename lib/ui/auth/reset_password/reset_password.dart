import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

/// 🔐 Reset Password Page
///
/// Presentation layer - Faqat UI va user interaction
class ResetPassword extends StatefulWidget {
  final String email;
  const ResetPassword({super.key, required this.email});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  // 📝 Text Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  // 🔐 Use Case
  final PasswordResetUseCase _passwordResetUseCase =
      Get.find<PasswordResetUseCase>();

  // 🌍 Locale
  String _locale = "uz";

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email;
    log("Reset password page opened for: ${widget.email}");
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  /// 🔄 Parolni tiklash
  Future<void> _handleResetPassword() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    final newPassword = _newPasswordController.text.trim();

    try {
      await EasyLoading.show(status: 'Yangilanmoqda...');

      // ✅ Use case orqali business logic
      final message = await _passwordResetUseCase.call(
        email: email,
        otp: otp,
        newPassword: newPassword,
        lang: _locale,
      );

      await EasyLoading.dismiss();

      // ✅ Success - Sign in page'ga yo'naltirish
      Get.snackbar(
        '✅ Muvaffaqiyatli',
        message,
        backgroundColor: AppColors.green,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
      );

      // 2 sekunddan keyin sign in page'ga o'tish
      await Future.delayed(const Duration(seconds: 2));
      Get.offAllNamed(RoutePath.signIn);
    } catch (e) {
      await EasyLoading.dismiss();

      // ❌ Error - O'sha page'da qoladi
      Get.snackbar(
        'Xato',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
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
        title: Text(context.l10n!.resetPassword, style: AppTextStyle.forAppBar),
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
                  child: Column(
                    children: [
                      AppDimens.height40,

                      // 📧 Email field (readonly)
                      Input(
                        hintText: context.l10n!.email,
                        text: context.l10n!.email,
                        controller: _emailController,
                        // enabled: false, // Read-only
                      ),

                      AppDimens.height10,

                      // 🔑 OTP field
                      Input(
                        hintText: 'OTP kodni kiriting',
                        text: context.l10n!.otp,
                        controller: _otpController,
                        //   keyboardType: TextInputType.number,
                      ),

                      AppDimens.height10,

                      // 🔒 New password field
                      Input(
                        hintText: context.l10n!.newPassword,
                        text: context.l10n!.parol,
                        controller: _newPasswordController,

                        ///: true,
                      ),

                      AppDimens.height20,

                      // ✅ Submit button
                      Button(
                        txt: context.l10n!.send,
                        onTap: _handleResetPassword,
                        width: double.infinity,
                      ),

                      AppDimens.height40,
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
