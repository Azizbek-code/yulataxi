import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class ResetPassword extends StatefulWidget {
  final String email; // Actually phone
  const ResetPassword({super.key, required this.email});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final TextEditingController _passwordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phone = Get.arguments['phone'] ?? widget.email;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: const BackButton(),
        title: Text(context.l10n!.resetPassword),
      ),
      body: Padding(
        padding: AppDimens.p12,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Yangi parolni kiriting",
                style: AppTextStyle.heading3,
              ),
              AppDimens.height20,
              
              Input(
                controller: _passwordController,
                obscureText: _obscure,
                text: "Yangi parol",
                hintText: "Kamida 6 ta belgi",
                icon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.greey,
                  ),
                ),
              ),
              
              AppDimens.height20,
              
              Obx(() => Button(
                txt: _authController.isLoading.value ? "Yuklanmoqda..." : "Parolni yangilash",
                onTap: () {
                   final pass = _passwordController.text.trim();
                   if (pass.length < 6) {
                      Get.snackbar("Xato", "Parol kamida 6 ta belgi bo'lishi kerak", backgroundColor: AppColors.red, colorText: Colors.white);
                      return;
                   }
                   _authController.resetPassword(phone, pass);
                },
              )),
              
              AppDimens.height40,
            ],
          ),
        ),
      ),
    );
  }
}
