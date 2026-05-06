import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SignInWithPhone extends StatefulWidget {
  const SignInWithPhone({super.key});

  @override
  State<SignInWithPhone> createState() => _SignInWithPhoneState();
}

class _SignInWithPhoneState extends State<SignInWithPhone> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _obscure = true;
  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final rawPhone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (rawPhone.length < 9 || password.isEmpty) {
      AppDialog.error(
        context: context,
        content: "Telefon raqami va parolni kiriting",
        title: context.l10n!.error,
      );
      return;
    }
    
    await _authController.loginWithPhone(
      phone: rawPhone,
      password: password,
      context: context,
    );
  }

  @override
  void initState() {
    super.initState();
    _phoneController.text = "+998";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: AppDimens.height10,
        action: [
          IconButton(
            onPressed: () => openLanguageSheet(context),
            icon: buildLangIcon(context),
          ),
        ],
        title: Text(
          context.l10n!.signInWithPhone,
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
                  child: Column(
                    children: [
                      AppDimens.height40,
                      Input(
                        max: 13,
                        hintText: context.l10n!.inputPhone,
                        text: context.l10n!.phoneNumber,
                        isPhone: true,
                        controller: _phoneController,
                      ),

                      Input(
                        hintText: context.l10n!.inputPassword,
                        controller: _passwordController,
                        obscureText: _obscure,
                        text: context.l10n!.parol,
                        icon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.greey,
                          ),
                        ),
                      ),

                      Align(
                        alignment: Alignment.bottomRight,
                        child: TextButton(
                          onPressed: () {
                             final phone = _phoneController.text.trim();
                             if (phone.length < 9) {
                               Get.snackbar("Xato", "Parolni tiklash uchun telefon raqamingizni kiriting", backgroundColor: AppColors.red, colorText: Colors.white);
                               return;
                             }
                             _authController.sendResetOtp(phone);
                          },
                          child: Text(
                            context.l10n!.forgotPassword,
                            style: AppTextStyle.inter400Green,
                          ),
                        ),
                      ),

                      AppDimens.height20,

                      Obx(() => Button(
                        txt: _authController.isLoading.value
                            ? context.l10n!.loading
                            : context.l10n!.signIn,
                        onTap: _authController.isLoading.value ? () {} : _handleLogin,
                      )),

                      AppDimens.height20,

                      // Register Link
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Hisobingiz yo'qmi? ",
                              style: AppTextStyle.inter400,
                            ),
                            TextSpan(
                              text: context.l10n!.register,
                              style: AppTextStyle.inter400Green,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                   final phone = _phoneController.text.trim();
                                   if (phone.length < 9) {
                                      Get.snackbar("Xato", "Ro'yxatdan o'tish uchun telefon raqamingizni kiriting", backgroundColor: AppColors.red, colorText: Colors.white);
                                      return;
                                   }
                                   _authController.sendRegisterOtp(phone, context);
                                },
                            ),
                          ],
                        ),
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
